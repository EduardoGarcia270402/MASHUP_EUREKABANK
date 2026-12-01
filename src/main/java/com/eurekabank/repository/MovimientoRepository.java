package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Movimiento;
import jakarta.persistence.EntityManager;
import java.util.List;

/** Consultas y alta de movimientos. */
public class MovimientoRepository {

    /** Movimientos de una cuenta, del más reciente al más antiguo. */
    public List<Movimiento> listarPorCuenta(Long idCuenta) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT m FROM Movimiento m WHERE m.cuenta.idCuenta = :idCuenta "
                    + "ORDER BY m.fecha DESC, m.idMovimiento DESC",
                    Movimiento.class)
                .setParameter("idCuenta", idCuenta)
                .getResultList();
        } finally {
            em.close();
        }
    }

    /** Guarda el movimiento dentro de la transacción del servicio. */
    public void guardar(EntityManager em, Movimiento movimiento) {
        em.persist(movimiento);
    }
}
