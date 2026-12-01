package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Cuenta;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;

/** Consultas de cuentas. Toda la persistencia pasa por JpaUtil. */
public class CuentaRepository {

    public List<Cuenta> listarPorCliente(Long idCliente) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT c FROM Cuenta c WHERE c.cliente.idCliente = :idCliente ORDER BY c.idCuenta",
                    Cuenta.class)
                .setParameter("idCliente", idCliente)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /** Devuelve la cuenta solo si pertenece al cliente indicado. */
    public Optional<Cuenta> buscarDelCliente(Long idCuenta, Long idCliente) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT c FROM Cuenta c WHERE c.idCuenta = :idCuenta AND c.cliente.idCliente = :idCliente",
                    Cuenta.class)
                .setParameter("idCuenta", idCuenta)
                .setParameter("idCliente", idCliente)
                .getResultStream()
                .findFirst();
        } finally {
            em.close();
        }
    }

    /**
     * Bloquea la cuenta para escritura dentro de una transacción ya abierta.
     * Se usa en depósitos, retiros y pagos para evitar saldos inconsistentes.
     */
    public Cuenta bloquear(EntityManager em, Long idCuenta) {
        return em.find(Cuenta.class, idCuenta, LockModeType.PESSIMISTIC_WRITE);
    }
}
