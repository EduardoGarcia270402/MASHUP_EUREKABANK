package com.eurekabank.controller;

import com.eurekabank.model.Usuario;
import com.eurekabank.service.AutenticacionService;
import com.eurekabank.util.Csrf;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Optional;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final AutenticacionService autenticacionService = new AutenticacionService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (Sesion.idCliente(request) != null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }
        // El formulario lleva un token de sesión: si se guardara en caché, al enviarlo caducado daría 403.
        response.setHeader("Cache-Control", "no-store");
        Csrf.token(request.getSession());
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!Csrf.esValido(request)) {
            // La página de ingreso se dejó abierta hasta que caducó la sesión: se muestra de nuevo con un token nuevo.
            response.setHeader("Cache-Control", "no-store");
            Csrf.token(request.getSession());
            request.setAttribute("error", "La página de ingreso caducó. Escribe tus datos de nuevo.");
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
            return;
        }

        Optional<Usuario> usuario = autenticacionService.autenticar(
            request.getParameter("username"), request.getParameter("password"));

        if (usuario.isEmpty()) {
            request.setAttribute("error", "Usuario o contraseña incorrectos.");
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
            return;
        }

        // Nueva sesión tras autenticar: evita fijación de sesión.
        request.getSession().invalidate();
        HttpSession session = request.getSession(true);
        Usuario u = usuario.get();
        session.setAttribute(Sesion.ID_USUARIO, u.getIdUsuario());
        session.setAttribute(Sesion.ID_CLIENTE, u.getCliente().getIdCliente());
        session.setAttribute(Sesion.USERNAME, u.getUsername());
        session.setAttribute(Sesion.NOMBRE, u.getCliente().getNombre() + " " + u.getCliente().getApellido());
        session.setAttribute(Sesion.ROL, u.getRol());
        Csrf.token(session);

        response.sendRedirect(request.getContextPath() + "/dashboard");
    }
}
