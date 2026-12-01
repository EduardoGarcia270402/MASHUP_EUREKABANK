package com.eurekabank.controller;

import com.eurekabank.model.CodigoQR;
import com.eurekabank.repository.CodigoQRRepository;
import com.eurekabank.repository.EstablecimientoRepository;
import com.eurekabank.service.EstablecimientoService;
import com.eurekabank.service.PagoException;
import com.eurekabank.util.Csrf;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/admin/establecimientos")
public class EstablecimientoAdminServlet extends HttpServlet {

    private final EstablecimientoService establecimientoService = new EstablecimientoService();
    private final EstablecimientoRepository establecimientoRepository = new EstablecimientoRepository();
    private final CodigoQRRepository codigoQRRepository = new CodigoQRRepository();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        cargarVista(request);
        request.getRequestDispatcher("/WEB-INF/views/admin/establecimientos.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        try {
            CodigoQR qr = establecimientoService.registrar(
                request.getParameter("nombre"),
                request.getParameter("ruc"),
                parsearId(request.getParameter("cuentaReceptora")));
            response.sendRedirect(request.getContextPath() + "/admin/establecimientos?creado=" + qr.getIdQR());
        } catch (PagoException e) {
            request.setAttribute("error", e.getMessage());
            cargarVista(request);
            request.getRequestDispatcher("/WEB-INF/views/admin/establecimientos.jsp").forward(request, response);
        }
    }

    private void cargarVista(HttpServletRequest request) {
        request.setAttribute("qrs", codigoQRRepository.listarConComercio());
        request.setAttribute("cuentas", establecimientoRepository.listarCuentasComercialesDisponibles());
    }

    private static Long parsearId(String texto) {
        try {
            return texto == null ? null : Long.valueOf(texto.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
