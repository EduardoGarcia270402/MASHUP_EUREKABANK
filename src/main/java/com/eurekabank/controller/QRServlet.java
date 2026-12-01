package com.eurekabank.controller;

import com.eurekabank.integration.QRGenerator;
import com.eurekabank.model.CodigoQR;
import com.eurekabank.repository.CodigoQRRepository;
import com.eurekabank.service.QRService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Optional;

@WebServlet("/admin/qr/imagen")
public class QRServlet extends HttpServlet {

    private final CodigoQRRepository codigoQRRepository = new CodigoQRRepository();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long idQR;
        try {
            idQR = Long.valueOf(request.getParameter("id"));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        Optional<CodigoQR> qr = codigoQRRepository.buscarPorId(idQR);
        if (qr.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        byte[] png = QRGenerator.generarPng(QRService.PREFIJO + qr.get().getToken());
        response.setContentType("image/png");
        response.setContentLength(png.length);
        response.getOutputStream().write(png);
    }
}
