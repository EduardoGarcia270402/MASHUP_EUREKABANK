package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Cuenta;
import com.eurekabank.model.Establecimiento;
import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

public class EstablecimientoRepository {

    public List<Establecimiento> listarTodos() {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT e FROM Establecimiento e JOIN FETCH e.cuentaReceptora ORDER BY e.nombre",
                    Establecimiento.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public Optional<Establecimiento> buscarPorId(Long idEstablecimiento) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT e FROM Establecimiento e JOIN FETCH e.cuentaReceptora WHERE e.idEstablecimiento = :id",
                    Establecimiento.class)
                .setParameter("id", idEstablecimiento)
                .getResultStream()
                .findFirst();
        } finally {
            em.close();
        }
    }

    // Cuentas COMERCIAL que todavía no son receptoras de ningún comercio (para el alta del administrador).
    public List<Cuenta> listarCuentasComercialesDisponibles() {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT c FROM Cuenta c WHERE c.tipo = :tipo AND NOT EXISTS "
                        + "(SELECT e FROM Establecimiento e WHERE e.cuentaReceptora = c) "
                        + "ORDER BY c.numeroCuenta",
                    Cuenta.class)
                .setParameter("tipo", "COMERCIAL")
                .getResultList();
        } finally {
            em.close();
        }
    }

    public boolean existeRuc(String ruc) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            Long total = em.createQuery("SELECT COUNT(e) FROM Establecimiento e WHERE e.ruc = :ruc", Long.class)
                .setParameter("ruc", ruc)
                .getSingleResult();
            return total > 0;
        } finally {
            em.close();
        }
    }

    // Se usan dentro de la transacción del llamador (EstablecimientoService).
    public boolean cuentaAsignada(EntityManager em, Long idCuenta) {
        Long total = em.createQuery(
                "SELECT COUNT(e) FROM Establecimiento e WHERE e.cuentaReceptora.idCuenta = :id", Long.class)
            .setParameter("id", idCuenta)
            .getSingleResult();
        return total > 0;
    }

    public Establecimiento guardar(EntityManager em, Establecimiento establecimiento) {
        em.persist(establecimiento);
        return establecimiento;
    }
}
