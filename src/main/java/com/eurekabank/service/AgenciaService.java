package com.eurekabank.service;

import com.eurekabank.dto.AgenciaDTO;
import com.eurekabank.model.Agencia;
import com.eurekabank.repository.AgenciaRepository;
import java.math.BigDecimal;
import java.util.List;
import java.util.Locale;

public class AgenciaService {

    private final AgenciaRepository repositorio;

    public AgenciaService() {
        this(new AgenciaRepository());
    }

    AgenciaService(AgenciaRepository repositorio) {
        this.repositorio = repositorio;
    }

    public List<AgenciaDTO> listarActivas() {
        return repositorio.listarActivas().stream().map(AgenciaDTO::desde).toList();
    }

    public List<Agencia> listarTodas() {
        return repositorio.listarTodas();
    }

    public void registrar(String codigo, String nombre, String direccion, String ciudad,
            String provincia, String telefono, String correo, BigDecimal latitud,
            BigDecimal longitud, String horario, String servicios) {
        codigo = requerido(codigo, "código", 15).toUpperCase(Locale.ROOT);
        nombre = requerido(nombre, "nombre", 100);
        direccion = requerido(direccion, "dirección", 200);
        ciudad = requerido(ciudad, "ciudad", 80);
        provincia = requerido(provincia, "provincia", 80);
        validarLongitud(telefono, "teléfono", 20);
        validarLongitud(correo, "correo", 120);
        validarLongitud(horario, "horario", 150);
        validarLongitud(servicios, "servicios", 500);
        if (latitud == null || latitud.compareTo(BigDecimal.valueOf(-90)) < 0
                || latitud.compareTo(BigDecimal.valueOf(90)) > 0) {
            throw new IllegalArgumentException("La latitud debe estar entre -90 y 90.");
        }
        if (longitud == null || longitud.compareTo(BigDecimal.valueOf(-180)) < 0
                || longitud.compareTo(BigDecimal.valueOf(180)) > 0) {
            throw new IllegalArgumentException("La longitud debe estar entre -180 y 180.");
        }
        if (repositorio.existeCodigo(codigo)) {
            throw new IllegalArgumentException("Ese código de agencia ya está registrado.");
        }

        Agencia agencia = new Agencia();
        agencia.setCodigo(codigo);
        agencia.setNombre(nombre);
        agencia.setDireccion(direccion);
        agencia.setCiudad(ciudad);
        agencia.setProvincia(provincia);
        agencia.setTelefono(limpio(telefono));
        agencia.setCorreo(limpio(correo));
        agencia.setLatitud(latitud);
        agencia.setLongitud(longitud);
        agencia.setHorario(limpio(horario));
        agencia.setServicios(limpio(servicios));
        agencia.setEstado("ACTIVA");
        repositorio.guardar(agencia);
    }

    public void cambiarEstado(Long id, String estado) {
        if (id == null || id <= 0) throw new IllegalArgumentException("Agencia inválida.");
        if (!"ACTIVA".equals(estado) && !"INACTIVA".equals(estado)) {
            throw new IllegalArgumentException("Estado inválido.");
        }
        repositorio.actualizarEstado(id, estado);
    }

    private static String requerido(String valor, String campo, int max) {
        String resultado = valor == null ? "" : valor.trim();
        if (resultado.isEmpty()) throw new IllegalArgumentException("El campo " + campo + " es obligatorio.");
        if (resultado.length() > max) throw new IllegalArgumentException("El campo " + campo + " supera " + max + " caracteres.");
        return resultado;
    }

    private static void validarLongitud(String valor, String campo, int max) {
        if (valor != null && valor.trim().length() > max) {
            throw new IllegalArgumentException("El campo " + campo + " supera " + max + " caracteres.");
        }
    }

    private static String limpio(String valor) {
        return valor == null || valor.isBlank() ? null : valor.trim();
    }
}
