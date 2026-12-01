package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Cuenta;
import jakarta.persistence.EntityManager;
import java.util.List;

public class CuentaPagoRepository {

    public List<Cuenta> listarActivasDeCliente(Long idCliente) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT c FROM Cuenta c WHERE c.cliente.idCliente = :id AND c.estado = :estado "
                        + "ORDER BY c.numeroCuenta",
                    Cuenta.class)
                .setParameter("id", idCliente)
                .setParameter("estado", "ACTIVA")
                .getResultList();
        } finally {
            em.close();
        }
    }
}
