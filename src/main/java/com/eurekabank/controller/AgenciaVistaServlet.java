package com.eurekabank.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/agencias")
public class AgenciaVistaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("agenciasApiUrl", request.getContextPath() + "/api/agencias");
        request.setAttribute("osrmUrl", "https://router.project-osrm.org/route/v1/driving/");
        request.getRequestDispatcher("/WEB-INF/views/agencias/agencias.jsp").forward(request, response);
    }
}
