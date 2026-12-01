package com.eurekabank.controller;

import com.eurekabank.config.JpaUtil;
import jakarta.persistence.EntityManager;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Prueba de conexión con MySQL (Tabla 12 del enunciado).
 * GET /salud -> {"bd":"OK","clientes":N,"cuentas":N,"agencias":N}
 */
@WebServlet("/salud")
public class SaludServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        try {
            EntityManager em = JpaUtil.getEntityManager();
            try {
                long clientes = em.createQuery("SELECT COUNT(c) FROM Cliente c", Long.class).getSingleResult();
                long cuentas = em.createQuery("SELECT COUNT(c) FROM Cuenta c", Long.class).getSingleResult();
                long agencias = em.createQuery("SELECT COUNT(a) FROM Agencia a", Long.class).getSingleResult();
                response.getWriter().printf(
                    "{\"bd\":\"OK\",\"clientes\":%d,\"cuentas\":%d,\"agencias\":%d}", clientes, cuentas, agencias);
            } finally {
                em.close();
            }
        } catch (RuntimeException e) {
            log("Fallo de conexión con la BD", e);
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            response.getWriter().print("{\"bd\":\"ERROR\",\"detalle\":\"revise el log de Payara\"}");
        }
    }
}
