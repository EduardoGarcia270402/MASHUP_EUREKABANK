package com.eurekabank.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public final class ConversionResultado {
    private final String numeroCuenta;
    private final BigDecimal saldoOriginal;
    private final String monedaOrigen;
    private final String monedaDestino;
    private final BigDecimal tasa;
    private final LocalDate fechaTasa;
    private final BigDecimal saldoConvertido;
    private final boolean tasaDisponible;

    public ConversionResultado(String numeroCuenta, BigDecimal saldoOriginal,
            String monedaOrigen, String monedaDestino, BigDecimal tasa, LocalDate fechaTasa,
            BigDecimal saldoConvertido, boolean tasaDisponible) {
        this.numeroCuenta = numeroCuenta;
        this.saldoOriginal = saldoOriginal;
        this.monedaOrigen = monedaOrigen;
        this.monedaDestino = monedaDestino;
        this.tasa = tasa;
        this.fechaTasa = fechaTasa;
        this.saldoConvertido = saldoConvertido;
        this.tasaDisponible = tasaDisponible;
    }

    public String getNumeroCuenta() { return numeroCuenta; }
    public BigDecimal getSaldoOriginal() { return saldoOriginal; }
    public String getMonedaOrigen() { return monedaOrigen; }
    public String getMonedaDestino() { return monedaDestino; }
    public BigDecimal getTasa() { return tasa; }
    public LocalDate getFechaTasa() { return fechaTasa; }
    public BigDecimal getSaldoConvertido() { return saldoConvertido; }
    public boolean isTasaDisponible() { return tasaDisponible; }
}
