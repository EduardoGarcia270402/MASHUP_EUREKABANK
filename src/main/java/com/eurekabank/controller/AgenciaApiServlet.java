package com.eurekabank.controller;

import com.eurekabank.service.AgenciaService;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/api/agencias")
public class AgenciaApiServlet extends HttpServlet {

    private final AgenciaService servicio = new AgenciaService();
    private final ObjectMapper json = new ObjectMapper();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        try {
            json.writeValue(response.getOutputStream(), servicio.listarActivas());
        } catch (RuntimeException e) {
            log("No se pudieron consultar las agencias activas.", e);
            response.resetBuffer();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            json.writeValue(response.getOutputStream(), java.util.Map.of(
                    "error", "No fue posible cargar las agencias en este momento."));
        }
    }
}
