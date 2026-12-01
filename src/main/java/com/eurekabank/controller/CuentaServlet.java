package com.eurekabank.controller;

import com.eurekabank.service.CuentaService;
import com.eurekabank.service.CuentaServiceImpl;
import com.eurekabank.util.Csrf;
import com.eurekabank.util.Flash;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * GET /cuentas: lista las cuentas del cliente en sesión con su saldo por
 * moneda. El id del cliente NUNCA llega por parámetro: sale de la sesión.
 */
@WebServlet("/cuentas")
public class CuentaServlet extends HttpServlet {

    private final CuentaService cuentaService = new CuentaServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long idCliente = Sesion.idCliente(request);
        if (idCliente == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        Csrf.token(request.getSession());
        request.setAttribute("resultado", request.getParameter("resultado"));
        request.setAttribute("motivo", Flash.leer(request));
        try {
            request.setAttribute("cuentas", cuentaService.listarCuentas(idCliente));
            request.setAttribute("totales", cuentaService.totalPorMoneda(idCliente));
        } catch (RuntimeException e) {
            log("No se pudieron listar las cuentas del cliente " + idCliente, e);
            request.setAttribute("error", "No fue posible cargar sus cuentas en este momento.");
        }
        request.getRequestDispatcher("/WEB-INF/views/banca/cuentas.jsp").forward(request, response);
    }
}
