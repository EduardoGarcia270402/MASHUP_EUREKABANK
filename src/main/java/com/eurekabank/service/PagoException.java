package com.eurekabank.service;

// Error de negocio del pago QR. El mensaje es el que puede ver el usuario; nunca incluye detalles internos.
public class PagoException extends RuntimeException {

    public PagoException(String mensaje) {
        super(mensaje);
    }

    public PagoException(String mensaje, Throwable causa) {
        super(mensaje, causa);
    }
}
