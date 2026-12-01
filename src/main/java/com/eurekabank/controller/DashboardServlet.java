package com.eurekabank.controller;

import com.eurekabank.service.CuentaService;
import com.eurekabank.service.CuentaServiceImpl;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Panel principal. Integrante A agrega aquí el resumen de cuentas; los
 * enlaces de los otros módulos no se tocan.
 */
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    private final CuentaService cuentaService = new CuentaServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long idCliente = Sesion.idCliente(request);
        if (idCliente == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        try {
            request.setAttribute("cuentas", cuentaService.listarCuentas(idCliente));
            request.setAttribute("totales", cuentaService.totalPorMoneda(idCliente));
        } catch (RuntimeException e) {
            log("No se pudo armar el resumen de cuentas del cliente " + idCliente, e);
            request.setAttribute("errorResumen",
                "No fue posible cargar el resumen de cuentas en este momento.");
        }
        request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
    }
}
