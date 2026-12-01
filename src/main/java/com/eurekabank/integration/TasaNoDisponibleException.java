package com.eurekabank.integration;

public class TasaNoDisponibleException extends RuntimeException {

    public TasaNoDisponibleException(String message) {
        super(message);
    }

    public TasaNoDisponibleException(String message, Throwable cause) {
        super(message, cause);
    }
}
