package com.eurekabank.service;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Cliente;
import com.eurekabank.model.CodigoQR;
import com.eurekabank.model.Cuenta;
import com.eurekabank.model.Establecimiento;
import com.eurekabank.model.Movimiento;
import com.eurekabank.model.Pago;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.LockModeType;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Pattern;

public class PagoService {

    private static final Logger LOG = Logger.getLogger(PagoService.class.getName());
    private static final Pattern CLAVE_VALIDA = Pattern.compile("[A-Za-z0-9-]{1,64}");
    private static final String ALFABETO_REFERENCIA = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final DateTimeFormatter FORMATO_FECHA = DateTimeFormatter.BASIC_ISO_DATE;
    private static final String MENSAJE_ERROR = "No se pudo completar el pago. Intente de nuevo.";

    private final QRService qrService = new QRService();
    private final SecureRandom random = new SecureRandom();

    // Procesa el pago en una sola transacción. Si ya existe un pago con la misma clave de idempotencia
    // (doble clic o recarga del formulario), devuelve ese pago sin debitar nada más.
    public Pago procesarPago(Long idCliente, Long idCuentaOrigen, String contenidoQR,
                             BigDecimal importe, String claveIdempotencia) {
        BigDecimal valor = validarImporte(importe);
        validarClave(claveIdempotencia);
        if (idCliente == null || idCuentaOrigen == null) {
            throw new PagoException("La operación no es válida.");
        }
        // Rechazo rápido del QR antes de abrir la transacción; se vuelve a comprobar dentro de ella.
        QRService.QRValido qrValido = qrService.validarContenido(contenidoQR);

        EntityManager em = JpaUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();

            CodigoQR qr = em.find(CodigoQR.class, qrValido.qr().getIdQR());
            if (qr == null) {
                throw new PagoException("El código QR no es válido.");
            }
            Establecimiento establecimiento = qr.getEstablecimiento();
            qrService.verificarVigente(qr, establecimiento);
            Long idCuentaComercio = establecimiento.getCuentaReceptora().getIdCuenta();
            if (idCuentaComercio.equals(idCuentaOrigen)) {
                throw new PagoException("La cuenta de origen y la del comercio no pueden ser la misma.");
            }

            // Bloqueo de las dos cuentas siempre en orden ascendente de id para evitar interbloqueos.
            Long primerId = Math.min(idCuentaOrigen, idCuentaComercio);
            Long segundoId = Math.max(idCuentaOrigen, idCuentaComercio);
            Cuenta primera = em.find(Cuenta.class, primerId, LockModeType.PESSIMISTIC_WRITE);
            Cuenta segunda = em.find(Cuenta.class, segundoId, LockModeType.PESSIMISTIC_WRITE);
            if (primera == null || segunda == null) {
                throw new PagoException("La cuenta indicada no existe.");
            }
            Cuenta origen = idCuentaOrigen.equals(primerId) ? primera : segunda;
            Cuenta destino = origen == primera ? segunda : primera;

            List<Pago> previos = em.createQuery(
                    "SELECT p FROM Pago p JOIN FETCH p.establecimiento WHERE p.claveIdempotencia = :clave",
                    Pago.class)
                .setParameter("clave", claveIdempotencia)
                .getResultList();
            if (!previos.isEmpty()) {
                Pago previo = previos.get(0);
                if (!idCliente.equals(previo.getCliente().getIdCliente())) {
                    throw new PagoException("La operación no es válida.");
                }
                tx.commit();
                return previo;
            }

            if (!idCliente.equals(origen.getCliente().getIdCliente())) {
                throw new PagoException("La cuenta de origen no pertenece al cliente en sesión.");
            }
            if (!"ACTIVA".equals(origen.getEstado()) || !"ACTIVA".equals(destino.getEstado())) {
                throw new PagoException("Una de las cuentas no está activa.");
            }
            if (!origen.getMoneda().equals(destino.getMoneda())) {
                throw new PagoException("Las cuentas deben tener la misma moneda.");
            }
            if (origen.getSaldo().compareTo(valor) < 0) {
                throw new PagoException("Saldo insuficiente para realizar el pago.");
            }

            BigDecimal saldoOrigen = origen.getSaldo().subtract(valor).setScale(2, RoundingMode.HALF_EVEN);
            BigDecimal saldoDestino = destino.getSaldo().add(valor).setScale(2, RoundingMode.HALF_EVEN);
            origen.setSaldo(saldoOrigen);
            destino.setSaldo(saldoDestino);

            String referencia = generarReferencia();
            String nombreComercio = establecimiento.getNombre();

            Movimiento salida = new Movimiento();
            salida.setCuenta(origen);
            salida.setTipo("PAGO_QR_SALIDA");
            salida.setValor(valor);
            salida.setSaldoResultante(saldoOrigen);
            salida.setDescripcion("Pago QR " + referencia + " a " + nombreComercio);

            Movimiento entrada = new Movimiento();
            entrada.setCuenta(destino);
            entrada.setTipo("PAGO_QR_ENTRADA");
            entrada.setValor(valor);
            entrada.setSaldoResultante(saldoDestino);
            entrada.setDescripcion("Cobro QR " + referencia);

            Pago pago = new Pago();
            pago.setReferencia(referencia);
            pago.setCliente(em.getReference(Cliente.class, idCliente));
            pago.setCuentaOrigen(origen);
            pago.setEstablecimiento(establecimiento);
            pago.setCodigoQR(qr);
            pago.setImporte(valor);
            pago.setMoneda(origen.getMoneda());
            pago.setEstado("COMPLETADO");
            pago.setClaveIdempotencia(claveIdempotencia);
            pago.setFechaPago(LocalDateTime.now());

            em.persist(salida);
            em.persist(entrada);
            em.persist(pago);
            tx.commit();
            return pago;
        } catch (PagoException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            LOG.log(Level.SEVERE, "Error al procesar el pago QR", e);
            throw new PagoException(MENSAJE_ERROR, e);
        } finally {
            em.close();
        }
    }

    // RF21: revierte un pago COMPLETADO. Mismo orden de bloqueo que el pago para no interbloquear
    // con pagos concurrentes. Los tipos caben en movimientos.tipo VARCHAR(20).
    public Pago anularPago(String referencia) {
        if (referencia == null || referencia.isBlank()) {
            throw new PagoException("Indique el pago a anular.");
        }
        EntityManager em = JpaUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();

            List<Pago> encontrados = em.createQuery(
                    "SELECT p FROM Pago p WHERE p.referencia = :referencia", Pago.class)
                .setParameter("referencia", referencia.trim())
                .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                .getResultList();
            if (encontrados.isEmpty()) {
                throw new PagoException("El pago indicado no existe.");
            }
            Pago pago = encontrados.get(0);
            if (!"COMPLETADO".equals(pago.getEstado())) {
                throw new PagoException("Solo se puede anular un pago completado.");
            }

            Long idCliente = pago.getCuentaOrigen().getIdCuenta();
            Long idComercio = pago.getEstablecimiento().getCuentaReceptora().getIdCuenta();
            Cuenta primera = em.find(Cuenta.class, Math.min(idCliente, idComercio), LockModeType.PESSIMISTIC_WRITE);
            Cuenta segunda = em.find(Cuenta.class, Math.max(idCliente, idComercio), LockModeType.PESSIMISTIC_WRITE);
            Cuenta cuentaCliente = idCliente.equals(primera.getIdCuenta()) ? primera : segunda;
            Cuenta cuentaComercio = cuentaCliente == primera ? segunda : primera;

            BigDecimal importe = pago.getImporte();
            if (cuentaComercio.getSaldo().compareTo(importe) < 0) {
                throw new PagoException("El comercio no tiene saldo suficiente para revertir el pago.");
            }

            BigDecimal saldoComercio = cuentaComercio.getSaldo().subtract(importe).setScale(2, RoundingMode.HALF_EVEN);
            BigDecimal saldoCliente = cuentaCliente.getSaldo().add(importe).setScale(2, RoundingMode.HALF_EVEN);
            cuentaComercio.setSaldo(saldoComercio);
            cuentaCliente.setSaldo(saldoCliente);

            Movimiento salida = new Movimiento();
            salida.setCuenta(cuentaComercio);
            salida.setTipo("REVERSO_QR_SALIDA");
            salida.setValor(importe);
            salida.setSaldoResultante(saldoComercio);
            salida.setDescripcion("Reverso del pago QR " + pago.getReferencia());

            Movimiento entrada = new Movimiento();
            entrada.setCuenta(cuentaCliente);
            entrada.setTipo("REVERSO_QR_ENTRADA");
            entrada.setValor(importe);
            entrada.setSaldoResultante(saldoCliente);
            entrada.setDescripcion("Devolución del pago QR " + pago.getReferencia());

            pago.setEstado("ANULADO");
            em.persist(salida);
            em.persist(entrada);
            tx.commit();
            return pago;
        } catch (PagoException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            LOG.log(Level.SEVERE, "Error al anular el pago QR " + referencia, e);
            throw new PagoException("No se pudo anular el pago. Intente de nuevo.", e);
        } finally {
            em.close();
        }
    }

    private static BigDecimal validarImporte(BigDecimal importe) {
        if (importe == null || importe.signum() <= 0) {
            throw new PagoException("El importe debe ser mayor que cero.");
        }
        if (importe.stripTrailingZeros().scale() > 2) {
            throw new PagoException("El importe admite como máximo 2 decimales.");
        }
        return importe.setScale(2, RoundingMode.HALF_EVEN);
    }

    private static void validarClave(String claveIdempotencia) {
        if (claveIdempotencia == null || !CLAVE_VALIDA.matcher(claveIdempotencia).matches()) {
            throw new PagoException("La operación no es válida. Vuelva a confirmar el pago.");
        }
    }

    private String generarReferencia() {
        StringBuilder ref = new StringBuilder("PQR-").append(LocalDate.now().format(FORMATO_FECHA)).append('-');
        for (int i = 0; i < 6; i++) {
            ref.append(ALFABETO_REFERENCIA.charAt(random.nextInt(ALFABETO_REFERENCIA.length())));
        }
        return ref.toString();
    }
}
