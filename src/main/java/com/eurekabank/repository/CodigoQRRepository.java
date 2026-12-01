package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.CodigoQR;
import jakarta.persistence.EntityManager;
import java.util.List;
import java.util.Optional;

public class CodigoQRRepository {

    // Trae también el comercio y su cuenta receptora para usarlos fuera de la sesión de JPA.
    public Optional<CodigoQR> buscarPorToken(String token) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT q FROM CodigoQR q JOIN FETCH q.establecimiento e JOIN FETCH e.cuentaReceptora "
                        + "WHERE q.token = :token",
                    CodigoQR.class)
                .setParameter("token", token)
                .getResultStream()
                .findFirst();
        } finally {
            em.close();
        }
    }

    public Optional<CodigoQR> buscarPorId(Long idQR) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return Optional.ofNullable(em.find(CodigoQR.class, idQR));
        } finally {
            em.close();
        }
    }

    public List<CodigoQR> listarConComercio() {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT q FROM CodigoQR q JOIN FETCH q.establecimiento e JOIN FETCH e.cuentaReceptora "
                        + "ORDER BY e.nombre",
                    CodigoQR.class)
                .getResultList();
        } finally {
            em.close();
        }
    }

    // Se usa dentro de la transacción del llamador (EstablecimientoService).
    public CodigoQR guardar(EntityManager em, CodigoQR codigoQR) {
        em.persist(codigoQR);
        return codigoQR;
    }
}
