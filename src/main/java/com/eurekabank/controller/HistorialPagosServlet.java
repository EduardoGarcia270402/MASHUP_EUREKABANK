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
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/pagos/historial")
public class HistorialPagosServlet extends HttpServlet {

    private final PagoRepository pagoRepository = new PagoRepository();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Pago> pagos = pagoRepository.buscarPorClienteOrdenadoPorFecha(Sesion.idCliente(request));
        List<FilaPago> filas = new ArrayList<>();
        for (Pago pago : pagos) {
            filas.add(new FilaPago(pago));
        }
        request.setAttribute("pagos", filas);
        request.getRequestDispatcher("/WEB-INF/views/qr/historial-pagos.jsp").forward(request, response);
    }

    public static class FilaPago {

        private final String referencia;
        private final String fecha;
        private final String comercio;
        private final BigDecimal importe;
        private final String moneda;
        private final String estado;

        FilaPago(Pago pago) {
            this.referencia = pago.getReferencia();
            this.fecha = ComprobanteServlet.formatear(pago);
            this.comercio = pago.getEstablecimiento().getNombre();
            this.importe = pago.getImporte();
            this.moneda = pago.getMoneda();
            this.estado = pago.getEstado();
        }

        public String getReferencia() {
            return referencia;
        }

        public String getFecha() {
            return fecha;
        }

        public String getComercio() {
            return comercio;
        }

        public BigDecimal getImporte() {
            return importe;
        }

        public String getMoneda() {
            return moneda;
        }

        public String getEstado() {
            return estado;
        }
    }
}
