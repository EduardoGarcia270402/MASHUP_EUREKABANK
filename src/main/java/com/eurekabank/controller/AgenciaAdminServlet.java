package com.eurekabank.controller;

import com.eurekabank.model.Agencia;
import com.eurekabank.service.AgenciaService;
import com.eurekabank.util.Csrf;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;

@WebServlet("/admin/agencias")
public class AgenciaAdminServlet extends HttpServlet {

    private final AgenciaService servicio = new AgenciaService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("agencias", servicio.listarTodas());
            request.getRequestDispatcher("/WEB-INF/views/admin/agencias.jsp").forward(request, response);
        } catch (RuntimeException e) {
            log("No se pudo cargar la administración de agencias.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        request.setCharacterEncoding("UTF-8");
        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        try {
            String accion = request.getParameter("accion");
            if ("estado".equals(accion)) {
                servicio.cambiarEstado(numeroLong(request.getParameter("id")), request.getParameter("estado"));
            } else if ("crear".equals(accion)) {
                servicio.registrar(
                    request.getParameter("codigo"), request.getParameter("nombre"),
                    request.getParameter("direccion"), request.getParameter("ciudad"),
                    request.getParameter("provincia"), request.getParameter("telefono"),
                    request.getParameter("correo"), decimal(request.getParameter("latitud")),
                    decimal(request.getParameter("longitud")), request.getParameter("horario"),
                    request.getParameter("servicios"));
            } else {
                throw new IllegalArgumentException("Acción inválida.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/agencias?resultado=ok");
        } catch (IllegalArgumentException e) {
            response.sendRedirect(request.getContextPath() + "/admin/agencias?resultado=error&detalle="
                    + java.net.URLEncoder.encode(e.getMessage(), java.nio.charset.StandardCharsets.UTF_8));
        } catch (RuntimeException e) {
            log("Error al guardar cambios de agencias.", e);
            response.sendRedirect(request.getContextPath() + "/admin/agencias?resultado=error");
        }
    }

    private static Long numeroLong(String valor) {
        try { return Long.valueOf(valor); }
        catch (RuntimeException e) { throw new IllegalArgumentException("Agencia inválida."); }
    }

    private static BigDecimal decimal(String valor) {
        try { return new BigDecimal(valor); }
        catch (RuntimeException e) { throw new IllegalArgumentException("Latitud y longitud deben ser números válidos."); }
    }
}
