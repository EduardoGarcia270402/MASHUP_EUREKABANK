package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.dto.CuentaConversionDTO;
import com.eurekabank.model.Cuenta;
import jakarta.persistence.EntityManager;
import java.util.List;

/** Consultas de cuentas que pertenecen al cliente para el módulo de conversión. */
public class ConversionRepository {

    public List<CuentaConversionDTO> listarActivas(Long idCliente) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT c FROM Cuenta c WHERE c.cliente.idCliente = :idCliente "
                    + "AND c.estado = :estado ORDER BY c.numeroCuenta", Cuenta.class)
                .setParameter("idCliente", idCliente)
                .setParameter("estado", "ACTIVA")
                .getResultList().stream()
                .map(ConversionRepository::resumen)
                .toList();
        } finally {
            em.close();
        }
    }

    public CuentaConversionDTO buscarActivaDeCliente(Long idCuenta, Long idCliente) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            List<Cuenta> cuentas = em.createQuery(
                    "SELECT c FROM Cuenta c WHERE c.idCuenta = :idCuenta "
                    + "AND c.cliente.idCliente = :idCliente AND c.estado = :estado", Cuenta.class)
                .setParameter("idCuenta", idCuenta)
                .setParameter("idCliente", idCliente)
                .setParameter("estado", "ACTIVA")
                .setMaxResults(1)
                .getResultList();
            return cuentas.isEmpty() ? null : resumen(cuentas.get(0));
        } finally {
            em.close();
        }
    }

    private static CuentaConversionDTO resumen(Cuenta cuenta) {
        return new CuentaConversionDTO(cuenta.getIdCuenta(), cuenta.getNumeroCuenta(),
                cuenta.getTipo(), cuenta.getSaldo(), cuenta.getMoneda());
    }
}
