package com.eurekabank.controller;

import com.eurekabank.model.Cuenta;
import com.eurekabank.model.Movimiento;
import com.eurekabank.service.AccesoDenegadoException;
import com.eurekabank.service.CuentaService;
import com.eurekabank.service.CuentaServiceImpl;
import com.eurekabank.service.OperacionBancariaException;
import com.eurekabank.util.Csrf;
import com.eurekabank.util.Flash;
import com.eurekabank.util.Sesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;

/**
 * Movimientos de una cuenta del cliente en sesión.
 * GET  /movimientos?idCuenta=N -> historial + formulario de depósito/retiro
 * POST /movimientos            -> registra la operación y aplica PRG
 */
@WebServlet("/movimientos")
public class MovimientoServlet extends HttpServlet {

    private static final DateTimeFormatter FORMATO_FECHA =
        DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final CuentaService cuentaService = new CuentaServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long idCliente = Sesion.idCliente(request);
        if (idCliente == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        Long idCuenta = parsearId(request.getParameter("idCuenta"));
        if (idCuenta == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Cuenta no indicada.");
            return;
        }

        try {
            Optional<Cuenta> cuenta = cuentaService.buscarCuentaDelCliente(idCuenta, idCliente);
            if (cuenta.isEmpty()) {
                // La cuenta no existe o es de otro cliente: 403 sin revelar cuál.
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            List<MovimientoVista> movimientos = cuentaService.listarMovimientos(idCuenta, idCliente)
                .stream()
                .map(this::aVista)
                .toList();

            Csrf.token(request.getSession());
            request.setAttribute("cuenta", cuenta.get());
            request.setAttribute("movimientos", movimientos);
            request.setAttribute("resultado", request.getParameter("resultado"));
            request.setAttribute("motivo", Flash.leer(request));
            request.getRequestDispatcher("/WEB-INF/views/banca/movimientos.jsp")
                .forward(request, response);
        } catch (AccesoDenegadoException e) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
        } catch (RuntimeException e) {
            log("No se pudieron obtener los movimientos de la cuenta " + idCuenta, e);
            request.setAttribute("error", "No fue posible cargar los movimientos en este momento.");
            request.getRequestDispatcher("/WEB-INF/views/banca/movimientos.jsp")
                .forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!Csrf.esValido(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        Long idCliente = Sesion.idCliente(request);
        if (idCliente == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        Long idCuenta = parsearId(request.getParameter("idCuenta"));
        if (idCuenta == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Cuenta no indicada.");
            return;
        }

        try {
            cuentaService.registrarOperacion(
                idCuenta, idCliente, request.getParameter("tipo"), request.getParameter("valor"));
            redirigir(request, response, "ok", "/movimientos?idCuenta=" + idCuenta);
        } catch (AccesoDenegadoException e) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
        } catch (OperacionBancariaException e) {
            redirigirError(request, response, idCuenta, idCliente, e.getMessage());
        } catch (RuntimeException e) {
            log("Error al registrar la operación de la cuenta " + idCuenta, e);
            redirigirError(request, response, idCuenta, idCliente,
                "No se pudo completar la operación. Intente nuevamente.");
        }
    }

    /**
     * PRG: si la cuenta es del cliente, se vuelve a su historial con el motivo;
     * si no (cuenta inexistente o ajena), se vuelve a la lista de cuentas para
     * no perder el mensaje con un 403.
     */
    private void redirigirError(HttpServletRequest request, HttpServletResponse response,
                                Long idCuenta, Long idCliente, String mensaje) throws IOException {
        String destino;
        if (cuentaService.buscarCuentaDelCliente(idCuenta, idCliente).isPresent()) {
            destino = "/movimientos?idCuenta=" + idCuenta;
        } else {
            destino = "/cuentas";
        }
        Flash.guardar(request.getSession(), mensaje);
        redirigir(request, response, "error", destino);
    }

    private void redirigir(HttpServletRequest request, HttpServletResponse response,
                           String resultado, String destino) throws IOException {
        String separador = destino.contains("?") ? "&" : "?";
        String url = request.getContextPath() + destino + separador + "resultado=" + resultado;
        response.sendRedirect(url);
    }

    private MovimientoVista aVista(Movimiento movimiento) {
        String fecha = movimiento.getFecha() == null ? "" : movimiento.getFecha().format(FORMATO_FECHA);
        return new MovimientoVista(
            movimiento.getTipo(),
            movimiento.getValor(),
            fecha,
            movimiento.getDescripcion(),
            movimiento.getSaldoResultante());
    }

    private Long parsearId(String texto) {
        if (texto == null || texto.isBlank()) {
            return null;
        }
        try {
            return Long.valueOf(texto.trim());
        } catch (IllegalArgumentException e) {
            return null;
        }
    }
}
