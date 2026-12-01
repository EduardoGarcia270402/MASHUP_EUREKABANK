package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Pago;
import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

public class PagoRepository {

    public List<Pago> buscarPorClienteOrdenadoPorFecha(Long idCliente) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT p FROM Pago p JOIN FETCH p.establecimiento WHERE p.cliente.idCliente = :idCliente "
                        + "ORDER BY p.fechaCreacion DESC, p.idPago DESC",
                    Pago.class)
                .setParameter("idCliente", idCliente)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public List<Pago> listarRecientes(int maximo) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT p FROM Pago p JOIN FETCH p.cliente JOIN FETCH p.establecimiento "
                        + "ORDER BY p.fechaCreacion DESC, p.idPago DESC",
                    Pago.class)
                .setMaxResults(maximo)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public Optional<Pago> buscarPorReferencia(String referencia) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT p FROM Pago p JOIN FETCH p.cliente JOIN FETCH p.establecimiento JOIN FETCH p.cuentaOrigen "
                        + "WHERE p.referencia = :referencia",
                    Pago.class)
                .setParameter("referencia", referencia)
                .getResultStream()
                .findFirst();
        } finally {
            em.close();
        }
    }

    public Optional<Pago> buscarPorClaveIdempotencia(String claveIdempotencia) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT p FROM Pago p WHERE p.claveIdempotencia = :clave",
                    Pago.class)
                .setParameter("clave", claveIdempotencia)
                .getResultStream()
                .findFirst();
        } finally {
            em.close();
        }
    }
}
