package com.eurekabank.service;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.CodigoQR;
import com.eurekabank.model.Cuenta;
import com.eurekabank.model.Establecimiento;
import com.eurekabank.repository.CodigoQRRepository;
import com.eurekabank.repository.EstablecimientoRepository;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.LockModeType;
import java.util.UUID;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.util.regex.Pattern;

public class EstablecimientoService {

    private static final Logger LOG = Logger.getLogger(EstablecimientoService.class.getName());
    private static final Pattern RUC = Pattern.compile("\\d{13}");
    private static final String MENSAJE_ERROR = "No se pudo registrar el comercio. Intente de nuevo.";

    private final EstablecimientoRepository establecimientoRepository = new EstablecimientoRepository();
    private final CodigoQRRepository codigoQRRepository = new CodigoQRRepository();

    // Registra el comercio y su código QR (ACTIVO) en una sola transacción.
    public CodigoQR registrar(String nombre, String ruc, Long idCuentaReceptora) {
        String nombreLimpio = nombre == null ? "" : nombre.trim();
        if (nombreLimpio.length() < 3 || nombreLimpio.length() > 120) {
            throw new PagoException("El nombre del comercio debe tener entre 3 y 120 caracteres.");
        }
        String rucLimpio = ruc == null ? "" : ruc.trim();
        if (!RUC.matcher(rucLimpio).matches()) {
            throw new PagoException("El RUC debe tener 13 dígitos.");
        }
        if (idCuentaReceptora == null) {
            throw new PagoException("Seleccione la cuenta receptora del comercio.");
        }
        if (establecimientoRepository.existeRuc(rucLimpio)) {
            throw new PagoException("Ya existe un comercio con ese RUC.");
        }

        EntityManager em = JpaUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();

            Cuenta cuenta = em.find(Cuenta.class, idCuentaReceptora, LockModeType.PESSIMISTIC_WRITE);
            if (cuenta == null || !"COMERCIAL".equals(cuenta.getTipo())) {
                throw new PagoException("La cuenta receptora no es válida.");
            }
            if (establecimientoRepository.cuentaAsignada(em, idCuentaReceptora)) {
                throw new PagoException("La cuenta ya está asignada a otro comercio.");
            }

            Establecimiento establecimiento = new Establecimiento();
            establecimiento.setNombre(nombreLimpio);
            establecimiento.setRuc(rucLimpio);
            establecimiento.setCuentaReceptora(cuenta);
            establecimiento.setEstado("ACTIVO");
            establecimientoRepository.guardar(em, establecimiento);

            CodigoQR codigoQR = new CodigoQR();
            codigoQR.setEstablecimiento(establecimiento);
            codigoQR.setToken(UUID.randomUUID().toString());
            codigoQR.setEstado("ACTIVO");
            codigoQRRepository.guardar(em, codigoQR);

            tx.commit();
            return codigoQR;
        } catch (PagoException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            LOG.log(Level.SEVERE, "Error al registrar el comercio", e);
            throw new PagoException(MENSAJE_ERROR, e);
        } finally {
            em.close();
        }
    }
}
