package com.eurekabank.service;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Cuenta;
import com.eurekabank.model.Movimiento;
import com.eurekabank.repository.CuentaRepository;
import com.eurekabank.repository.MovimientoRepository;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;

/**
 * Implementación de las reglas de negocio de la banca. Toda escritura se hace
 * en una transacción con LockModeType.PESSIMISTIC_WRITE sobre la cuenta.
 */
public class CuentaServiceImpl implements CuentaService {

    private static final String ESTADO_ACTIVA = "ACTIVA";

    private final CuentaRepository cuentaRepository;
    private final MovimientoRepository movimientoRepository;

    public CuentaServiceImpl() {
        this(new CuentaRepository(), new MovimientoRepository());
    }

    CuentaServiceImpl(CuentaRepository cuentaRepository, MovimientoRepository movimientoRepository) {
        this.cuentaRepository = cuentaRepository;
        this.movimientoRepository = movimientoRepository;
    }

    @Override
    public List<Cuenta> listarCuentas(Long idCliente) {
        return cuentaRepository.listarPorCliente(idCliente);
    }

    @Override
    public Map<String, BigDecimal> totalPorMoneda(Long idCliente) {
        Map<String, BigDecimal> totales = new TreeMap<>();
        for (Cuenta cuenta : cuentaRepository.listarPorCliente(idCliente)) {
            totales.merge(cuenta.getMoneda(), cuenta.getSaldo(), BigDecimal::add);
        }
        return totales;
    }

    @Override
    public Optional<Cuenta> buscarCuentaDelCliente(Long idCuenta, Long idCliente) {
        if (idCuenta == null || idCliente == null) {
            return Optional.empty();
        }
        return cuentaRepository.buscarDelCliente(idCuenta, idCliente);
    }

    @Override
    public List<Movimiento> listarMovimientos(Long idCuenta, Long idCliente) {
        if (cuentaRepository.buscarDelCliente(idCuenta, idCliente).isEmpty()) {
            throw new AccesoDenegadoException();
        }
        return movimientoRepository.listarPorCuenta(idCuenta);
    }

    @Override
    public Movimiento registrarOperacion(Long idCuenta, Long idCliente, String tipo, String valorTexto) {
        BigDecimal valor = normalizarValor(parsearValor(valorTexto));
        OperacionBancaria operacion = OperacionBancaria.para(tipo);

        EntityManager em = JpaUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();

            Cuenta cuenta = cuentaRepository.bloquear(em, idCuenta);
            if (cuenta == null) {
                throw new OperacionBancariaException("La cuenta indicada no existe.");
            }
            if (!cuenta.getCliente().getIdCliente().equals(idCliente)) {
                throw new AccesoDenegadoException();
            }
            if (!ESTADO_ACTIVA.equals(cuenta.getEstado())) {
                throw new OperacionBancariaException(
                    "La cuenta no está activa; no admite depósitos ni retiros.");
            }

            BigDecimal nuevoSaldo = operacion.aplicar(cuenta.getSaldo(), valor);
            cuenta.setSaldo(nuevoSaldo);

            Movimiento movimiento = new Movimiento();
            movimiento.setCuenta(cuenta);
            movimiento.setTipo(operacion.getTipo());
            movimiento.setValor(valor);
            movimiento.setDescripcion(operacion.getDescripcion());
            movimiento.setSaldoResultante(nuevoSaldo);
            movimientoRepository.guardar(em, movimiento);

            tx.commit();
            return movimiento;
        } catch (RuntimeException e) {
            if (tx.isActive()) {
                tx.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }

    private BigDecimal parsearValor(String valorTexto) {
        if (valorTexto == null || valorTexto.isBlank()) {
            throw new OperacionBancariaException("Debe ingresar un valor.");
        }
        try {
            return new BigDecimal(valorTexto.trim().replace(',', '.'));
        } catch (IllegalArgumentException e) {
            // NumberFormatException hereda de IllegalArgumentException: un solo catch,
            // porque el multi-catch del enunciado no compila.
            throw new OperacionBancariaException("El valor ingresado no es un número válido.");
        }
    }

    private BigDecimal normalizarValor(BigDecimal valor) {
        if (valor.compareTo(BigDecimal.ZERO) <= 0) {
            throw new OperacionBancariaException("El valor debe ser mayor que cero.");
        }
        return valor.setScale(2, RoundingMode.HALF_EVEN);
    }
}
