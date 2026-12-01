package com.eurekabank.service;

/**
 * El recurso pedido (cuenta, movimiento...) no pertenece al cliente en sesión.
 * El servlet lo traduce a un 403; no se revela si el recurso existe o no.
 */
public class AccesoDenegadoException extends RuntimeException {

    public AccesoDenegadoException() {
        super("El recurso solicitado no pertenece al cliente en sesión.");
    }

    public AccesoDenegadoException(String mensaje) {
        super(mensaje);
    }
}
