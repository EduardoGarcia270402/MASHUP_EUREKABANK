package com.eurekabank.filter;

import com.eurekabank.util.Sesion;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Protege toda la aplicación. Rutas públicas: login, estáticos y /salud.
 * /admin/* exige rol ADMIN. Los módulos NO necesitan repetir este control,
 * pero SÍ deben verificar que los datos pedidos pertenezcan al cliente en sesión.
 */
@WebFilter("/*")
public class AutenticacionFilter extends HttpFilter {

    @Override
    protected void doFilter(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        String ruta = request.getRequestURI().substring(request.getContextPath().length());

        if (esPublica(ruta)) {
            chain.doFilter(request, response);
            return;
        }

        if (Sesion.idCliente(request) == null) {
            if (ruta.startsWith("/api/")) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            } else {
                response.sendRedirect(request.getContextPath() + "/login");
            }
            return;
        }

        if (ruta.startsWith("/admin") && !Sesion.esAdmin(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        response.setHeader("Cache-Control", "no-store");
        chain.doFilter(request, response);
    }

    private boolean esPublica(String ruta) {
        return ruta.equals("/") || ruta.equals("/index.jsp") || ruta.equals("/login")
            || ruta.equals("/salud") || ruta.startsWith("/css/") || ruta.startsWith("/js/")
            || ruta.startsWith("/img/");
    }
}
