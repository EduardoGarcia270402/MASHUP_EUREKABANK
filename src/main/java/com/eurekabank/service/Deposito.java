package com.eurekabank.service;

import java.math.BigDecimal;

/** Depósito en una cuenta: siempre suma el valor validado por el servicio. */
public final class Deposito implements OperacionBancaria {

    public static final String TIPO = "DEPOSITO";

    @Override
    public String getTipo() {
        return TIPO;
    }

    @Override
    public String getDescripcion() {
        return "Depósito en ventanilla";
    }

    @Override
    public BigDecimal aplicar(BigDecimal saldoActual, BigDecimal valor) {
        return saldoActual.add(valor);
    }
}
