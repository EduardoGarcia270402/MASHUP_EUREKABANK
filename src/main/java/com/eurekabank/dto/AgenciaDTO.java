package com.eurekabank.dto;

import com.eurekabank.model.Agencia;
import java.math.BigDecimal;

/** Campos públicos de una agencia; evita exponer la entidad JPA directamente. */
public record AgenciaDTO(
        Long idAgencia,
        String codigo,
        String nombre,
        String direccion,
        String ciudad,
        String telefono,
        String horario,
        String servicios,
        BigDecimal latitud,
        BigDecimal longitud) {

    public static AgenciaDTO desde(Agencia agencia) {
        return new AgenciaDTO(
            agencia.getIdAgencia(), agencia.getCodigo(), agencia.getNombre(),
            agencia.getDireccion(), agencia.getCiudad(), agencia.getTelefono(),
            agencia.getHorario(), agencia.getServicios(), agencia.getLatitud(),
            agencia.getLongitud());
    }
}
