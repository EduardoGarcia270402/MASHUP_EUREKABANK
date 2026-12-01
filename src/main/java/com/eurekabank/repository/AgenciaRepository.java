package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Agencia;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import java.util.List;

public class AgenciaRepository {

    public List<Agencia> listarActivas() {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM Agencia a WHERE a.estado = :estado ORDER BY a.nombre",
                    Agencia.class)
                .setParameter("estado", "ACTIVA")
                .getResultList();
        } finally {
            em.close();
        }
    }

    public List<Agencia> listarTodas() {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery("SELECT a FROM Agencia a ORDER BY a.nombre", Agencia.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public boolean existeCodigo(String codigo) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT COUNT(a) FROM Agencia a WHERE a.codigo = :codigo", Long.class)
                .setParameter("codigo", codigo)
                .getSingleResult() > 0;
        } finally {
            em.close();
        }
    }

    public Agencia buscarPorId(Long id) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.find(Agencia.class, id);
        } finally {
            em.close();
        }
    }

    public void guardar(Agencia agencia) {
        EntityManager em = JpaUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.persist(agencia);
            tx.commit();
        } catch (RuntimeException e) {
            if (tx.isActive()) tx.rollback();
            throw e;
        } finally {
            em.close();
        }
    }

    public void actualizarEstado(Long id, String estado) {
        EntityManager em = JpaUtil.getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            Agencia agencia = em.find(Agencia.class, id);
            if (agencia == null) {
                throw new IllegalArgumentException("No se encontró la agencia.");
            }
            agencia.setEstado(estado);
            tx.commit();
        } catch (RuntimeException e) {
            if (tx.isActive()) tx.rollback();
            throw e;
        } finally {
            em.close();
        }
    }
}
