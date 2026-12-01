package com.eurekabank.controller;

import com.eurekabank.dto.CuentaConversionDTO;
import com.eurekabank.service.ConversionService;
import com.eurekabank.util.Csrf;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/conversion")
public class ConversionServlet extends HttpServlet {

    private final ConversionService servicio = new ConversionService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        cargarCuentas(request, response);
        if (response.isCommitted()) return;
        request.getRequestDispatcher("/WEB-INF/views/banca/conversion.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            Long idCuenta = Long.valueOf(request.getParameter("idCuenta"));
            String moneda = request.getParameter("monedaDestino");
            request.setAttribute("resultado", servicio.convertir(Sesion.idCliente(request), idCuenta, moneda));
        } catch (SecurityException e) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        } catch (IllegalArgumentException e) {
            request.setAttribute("errorConversion", e.getMessage());
        } catch (RuntimeException e) {
            log("No se pudo completar la conversión de moneda.", e);
            request.setAttribute("errorConversion", "No fue posible completar la consulta. Inténtalo de nuevo.");
        }

        cargarCuentas(request, response);
        if (response.isCommitted()) return;
        request.getRequestDispatcher("/WEB-INF/views/banca/conversion.jsp").forward(request, response);
    }

    private void cargarCuentas(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            List<CuentaConversionDTO> cuentas = servicio.listarCuentas(Sesion.idCliente(request));
            request.setAttribute("cuentas", cuentas);
            if (cuentas.isEmpty()) request.setAttribute("avisoCuentas", "No tienes cuentas activas para consultar.");
        } catch (RuntimeException e) {
            log("No se pudieron consultar las cuentas para conversión.", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}
