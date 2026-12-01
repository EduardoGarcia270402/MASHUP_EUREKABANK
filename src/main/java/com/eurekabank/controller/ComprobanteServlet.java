package com.eurekabank.controller;

import com.eurekabank.model.Pago;
import com.eurekabank.repository.PagoRepository;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.format.DateTimeFormatter;
import java.util.Optional;

@WebServlet("/pago/comprobante")
public class ComprobanteServlet extends HttpServlet {

    private static final DateTimeFormatter FORMATO_FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final PagoRepository pagoRepository = new PagoRepository();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long idCliente = Sesion.idCliente(request);
        String referencia = request.getParameter("ref");
        Optional<Pago> encontrado = referencia == null
            ? Optional.empty()
            : pagoRepository.buscarPorReferencia(referencia.trim());

        if (idCliente == null || encontrado.isEmpty()
                || !idCliente.equals(encontrado.get().getCliente().getIdCliente())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Pago pago = encontrado.get();
        String numero = pago.getCuentaOrigen().getNumeroCuenta();
        request.setAttribute("pago", pago);
        request.setAttribute("comercio", pago.getEstablecimiento().getNombre());
        request.setAttribute("cuentaEnmascarada", "******" + numero.substring(numero.length() - 4));
        request.setAttribute("fecha", formatear(pago));
        request.getRequestDispatcher("/WEB-INF/views/qr/comprobante.jsp").forward(request, response);
    }

    static String formatear(Pago pago) {
        return pago.getFechaPago() == null ? "" : pago.getFechaPago().format(FORMATO_FECHA);
    }
}
