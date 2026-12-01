package com.eurekabank.service;

/**
 * Error de negocio de la banca (valor inválido, cuenta inactiva, saldo
 * insuficiente...). El servlet muestra su mensaje al usuario, nunca el
 * stack trace.
 */
public class OperacionBancariaException extends RuntimeException {

    public OperacionBancariaException(String mensaje) {
        super(mensaje);
    }
}
