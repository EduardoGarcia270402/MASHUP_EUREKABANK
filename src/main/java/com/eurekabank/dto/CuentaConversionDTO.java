package com.eurekabank.dto;

import java.math.BigDecimal;

public final class CuentaConversionDTO {
    private final Long idCuenta;
    private final String numeroCuenta;
    private final String tipo;
    private final BigDecimal saldo;
    private final String moneda;

    public CuentaConversionDTO(Long idCuenta, String numeroCuenta, String tipo,
            BigDecimal saldo, String moneda) {
        this.idCuenta = idCuenta;
        this.numeroCuenta = numeroCuenta;
        this.tipo = tipo;
        this.saldo = saldo;
        this.moneda = moneda;
    }

    public Long getIdCuenta() { return idCuenta; }
    public String getNumeroCuenta() { return numeroCuenta; }
    public String getTipo() { return tipo; }
    public BigDecimal getSaldo() { return saldo; }
    public String getMoneda() { return moneda; }
}
