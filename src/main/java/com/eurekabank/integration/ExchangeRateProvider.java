package com.eurekabank.integration;

import java.math.BigDecimal;
import java.time.LocalDate;

/** Contrato para proveedores intercambiables de tasas de cambio. */
public interface ExchangeRateProvider {

    ExchangeRate obtenerTasa(String origen, String destino) throws TasaNoDisponibleException;

    record ExchangeRate(String origen, String destino, BigDecimal tasa, LocalDate fecha) {
    }
}
