package com.eurekabank.controller;

import com.eurekabank.model.Pago;
import com.eurekabank.repository.CuentaPagoRepository;
import com.eurekabank.service.PagoException;
import com.eurekabank.service.PagoService;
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
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/pago/confirmar")
public class ConfirmarPagoServlet extends HttpServlet {

    private final PagoService pagoService = new PagoService();
    private final QRService qrService = new QRService();
    private final CuentaPagoRepository cuentaPagoRepository = new CuentaPagoRepository();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String contenido = recortar(request.getParameter("contenidoQR"));
        String clave = recortar(request.getParameter("clave_idempotencia"));

        if (!Idempotencia.esValida(request.getSession(false), contenido, clave)) {
            request.setAttribute("error", "La operación no es válida. Vuelva a escanear el código del comercio.");
            request.getRequestDispatcher("/WEB-INF/views/qr/pago-qr.jsp").forward(request, response);
            return;
        }

        try {
            Long idCuenta = Long.valueOf(recortar(request.getParameter("idCuenta")));
            BigDecimal importe = new BigDecimal(recortar(request.getParameter("importe")).replace(',', '.'));
            Pago pago = pagoService.procesarPago(Sesion.idCliente(request), idCuenta, contenido, importe, clave);
            response.sendRedirect(request.getContextPath() + "/pago/comprobante?ref="
                + URLEncoder.encode(pago.getReferencia(), StandardCharsets.UTF_8));
        } catch (PagoException e) {
            mostrarConfirmacion(request, response, contenido, clave, e.getMessage());
        } catch (NumberFormatException | NullPointerException e) {
            mostrarConfirmacion(request, response, contenido, clave, "El importe o la cuenta no son válidos.");
        }
    }

    // Vuelve a mostrar la confirmación con el mismo QR y la misma clave para que el cliente corrija el dato.
    private void mostrarConfirmacion(HttpServletRequest request, HttpServletResponse response,
                                     String contenido, String clave, String error)
            throws ServletException, IOException {
        try {
            QRService.QRValido valido = qrService.validarContenido(contenido);
            request.setAttribute("establecimiento", valido.establecimiento());
            request.setAttribute("monedaComercio", valido.establecimiento().getCuentaReceptora().getMoneda());
            request.setAttribute("cuentas", cuentaPagoRepository.listarActivasDeCliente(Sesion.idCliente(request)));
            request.setAttribute("contenidoQR", contenido);
            request.setAttribute("claveIdempotencia", clave);
            request.setAttribute("error", error);
            request.getRequestDispatcher("/WEB-INF/views/qr/confirmar-pago.jsp").forward(request, response);
        } catch (PagoException e) {
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/qr/pago-qr.jsp").forward(request, response);
        }
    }

    private static String recortar(String texto) {
        return texto == null ? null : texto.trim();
    }
}
