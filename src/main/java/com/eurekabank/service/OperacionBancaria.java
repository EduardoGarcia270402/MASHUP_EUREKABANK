package com.eurekabank.service;

import java.math.BigDecimal;

/**
 * Estrategia polimórfica para las operaciones de banca: cada operación sabe
 * cómo calcular el saldo resultante y cómo describirse. El servicio no
 * necesita un if/else por tipo y agregar una operación nueva no lo modifica.
 */
public interface OperacionBancaria {

    /** Código que se guarda en la columna "tipo" de movimientos. */
    String getTipo();

    /** Descripción que se guarda en el movimiento. */
    String getDescripcion();

    /**
     * Calcula el nuevo saldo o lanza OperacionBancariaException si la
     * operación no es válida para ese saldo.
     */
    BigDecimal aplicar(BigDecimal saldoActual, BigDecimal valor);

    /** Fábrica a partir del parámetro "tipo" que llega del formulario. */
    static OperacionBancaria para(String tipo) {
        if (Deposito.TIPO.equalsIgnoreCase(tipo)) {
            return new Deposito();
        }
        if (Retiro.TIPO.equalsIgnoreCase(tipo)) {
            return new Retiro();
        }
        throw new OperacionBancariaException("Tipo de operación no válido.");
    }
}
