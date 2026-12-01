package com.eurekabank.controller;

import com.eurekabank.model.Pago;
import com.eurekabank.repository.PagoRepository;
import com.eurekabank.service.PagoException;
import com.eurekabank.service.PagoService;
import com.eurekabank.util.Csrf;
import com.eurekabank.util.Flash;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * RF21: el administrador consulta los pagos QR y anula los que correspondan.
 * /admin/* ya exige rol ADMIN en AutenticacionFilter.
 */
@WebServlet("/admin/pagos")
public class AdminPagosServlet extends HttpServlet {

    private static final int MAXIMO_PAGOS = 100;

    private final PagoRepository pagoRepository = new PagoRepository();
    private final PagoService pagoService = new PagoService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<FilaAdmin> filas = new ArrayList<>();
        for (Pago pago : pagoRepository.listarRecientes(MAXIMO_PAGOS)) {
            filas.add(new FilaAdmin(pago));
        }
        Csrf.token(request.getSession());
        request.setAttribute("pagos", filas);
        request.setAttribute("resultado", request.getParameter("resultado"));
        request.setAttribute("mensaje", Flash.leer(request));
        request.getRequestDispatcher("/WEB-INF/views/admin/pagos.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String resultado;
        try {
            Pago pago = pagoService.anularPago(request.getParameter("referencia"));
            Flash.guardar(request.getSession(), "Pago " + pago.getReferencia() + " anulado y devuelto al cliente.");
            resultado = "ok";
        } catch (PagoException e) {
            Flash.guardar(request.getSession(), e.getMessage());
            resultado = "error";
        }
        response.sendRedirect(request.getContextPath() + "/admin/pagos?resultado=" + resultado);
    }

    public static class FilaAdmin {

        private final String referencia;
        private final String fecha;
        private final String cliente;
        private final String comercio;
        private final String importe;
        private final String estado;

        FilaAdmin(Pago pago) {
            this.referencia = pago.getReferencia();
            this.fecha = ComprobanteServlet.formatear(pago);
            this.cliente = pago.getCliente().getNombre() + " " + pago.getCliente().getApellido();
            this.comercio = pago.getEstablecimiento().getNombre();
            this.importe = pago.getMoneda() + " " + pago.getImporte().toPlainString();
            this.estado = pago.getEstado();
        }

        public String getReferencia() {
            return referencia;
        }

        public String getFecha() {
            return fecha;
        }

        public String getCliente() {
            return cliente;
        }

        public String getComercio() {
            return comercio;
        }

        public String getImporte() {
            return importe;
        }

        public String getEstado() {
            return estado;
        }

        public boolean isAnulable() {
            return "COMPLETADO".equals(estado);
        }
    }
}
