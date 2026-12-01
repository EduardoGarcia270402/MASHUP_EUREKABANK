package com.eurekabank.service;

import com.eurekabank.model.Cuenta;
import com.eurekabank.model.Movimiento;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Optional;

/**
 * Contrato del módulo de banca. Los servlets y los JSP nunca hablan con
 * Hibernate directamente ni contienen reglas de negocio.
 */
public interface CuentaService {

    List<Cuenta> listarCuentas(Long idCliente);

    /** Saldo total por moneda (USD, EUR...) para el resumen del dashboard. */
    Map<String, BigDecimal> totalPorMoneda(Long idCliente);

    /** Empty si la cuenta no existe o es de otro cliente (nunca se distingue). */
    Optional<Cuenta> buscarCuentaDelCliente(Long idCuenta, Long idCliente);

    /**
     * Movimientos de una cuenta del cliente, ordenados por fecha descendente.
     *
     * @throws AccesoDenegadoException si la cuenta no es del cliente
     */
    List<Movimiento> listarMovimientos(Long idCuenta, Long idCliente);

    /**
     * Registra un depósito o retiro en una transacción con bloqueo pesimista.
     *
     * @return el movimiento creado
     * @throws OperacionBancariaException si la operación no cumple las reglas de negocio
     * @throws AccesoDenegadoException   si la cuenta no es del cliente
     */
    Movimiento registrarOperacion(Long idCuenta, Long idCliente, String tipo, String valorTexto);
}
