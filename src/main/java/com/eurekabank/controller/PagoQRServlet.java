package com.eurekabank.controller;

import com.eurekabank.repository.CuentaPagoRepository;
import com.eurekabank.service.PagoException;
import com.eurekabank.service.QRService;
import com.eurekabank.util.Csrf;
import com.eurekabank.util.Idempotencia;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/pago/qr")
public class PagoQRServlet extends HttpServlet {

    private final QRService qrService = new QRService();
    private final CuentaPagoRepository cuentaPagoRepository = new CuentaPagoRepository();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/qr/pago-qr.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String contenido = request.getParameter("contenidoQR");
        contenido = contenido == null ? null : contenido.trim();
        try {
            QRService.QRValido valido = qrService.validarContenido(contenido);
            request.setAttribute("establecimiento", valido.establecimiento());
            request.setAttribute("monedaComercio", valido.establecimiento().getCuentaReceptora().getMoneda());
            request.setAttribute("cuentas", cuentaPagoRepository.listarActivasDeCliente(Sesion.idCliente(request)));
            request.setAttribute("contenidoQR", contenido);
            request.setAttribute("claveIdempotencia", Idempotencia.generar(request.getSession(), contenido));
            request.getRequestDispatcher("/WEB-INF/views/qr/confirmar-pago.jsp").forward(request, response);
        } catch (PagoException e) {
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/qr/pago-qr.jsp").forward(request, response);
        }
    }
}
