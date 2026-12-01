package com.eurekabank.repository;

import com.eurekabank.config.JpaUtil;
import com.eurekabank.model.Usuario;
import jakarta.persistence.EntityManager;
import java.util.Optional;

public class UsuarioRepository {

    public Optional<Usuario> buscarPorUsername(String username) {
        EntityManager em = JpaUtil.getEntityManager();
        try {
            return em.createQuery(
                    "SELECT u FROM Usuario u JOIN FETCH u.cliente WHERE u.username = :username",
                    Usuario.class)
                .setParameter("username", username)
                .getResultStream()
                .findFirst();
        } finally {
            em.close();
        }
    }
}
