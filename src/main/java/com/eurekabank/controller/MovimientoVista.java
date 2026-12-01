package com.eurekabank.controller;

import java.math.BigDecimal;

/**
 * Vista de un movimiento con la fecha ya formateada. Se usa porque JSTL
 * fmt:formatDate no admite java.time.LocalDateTime.
 */
public class MovimientoVista {

    private final String tipo;
    private final BigDecimal valor;
    private final String fecha;
    private final String descripcion;
    private final BigDecimal saldoResultante;

    public MovimientoVista(String tipo, BigDecimal valor, String fecha, String descripcion,
                           BigDecimal saldoResultante) {
        this.tipo = tipo;
        this.valor = valor;
        this.fecha = fecha;
        this.descripcion = descripcion;
        this.saldoResultante = saldoResultante;
    }

    public String getTipo() {
        return tipo;
    }

    public BigDecimal getValor() {
        return valor;
    }

    public String getFecha() {
        return fecha;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public BigDecimal getSaldoResultante() {
        return saldoResultante;
    }
}
