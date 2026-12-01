package com.eurekabank.service;

import java.math.BigDecimal;
import java.math.RoundingMode;

public final class Retiro implements OperacionBancaria {

    public static final String TIPO = "RETIRO";

    @Override
    public String getTipo() {
        return TIPO;
    }

    @Override
    public String getDescripcion() {
        return "Retiro en ventanilla";
    }

    @Override
    public BigDecimal aplicar(BigDecimal saldoActual, BigDecimal valor) {
        if (saldoActual.compareTo(valor) < 0) {
            throw new OperacionBancariaException(
                "Saldo insuficiente. Saldo disponible: "
                + saldoActual.setScale(2, RoundingMode.HALF_EVEN).toPlainString() + ".");
        }
        return saldoActual.subtract(valor);
    }
}
