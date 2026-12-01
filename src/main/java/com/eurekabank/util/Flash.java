package com.eurekabank.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * Mensaje de un solo uso para el patrón Post/Redirect/Get. Se guarda en la
 * sesión y se retira al leerlo, así el texto con tildes no viaja por la URL
 * (el conector de Payara decodifica los parámetros como ISO-8859-1).
 */
public final class Flash {

    public static final String ATRIBUTO = "mensajeBanca";

    private Flash() {
    }

    public static void guardar(HttpSession sesion, String mensaje) {
        if (sesion != null && mensaje != null && !mensaje.isBlank()) {
            sesion.setAttribute(ATRIBUTO, mensaje);
        }
    }

    public static String leer(HttpServletRequest request) {
        HttpSession sesion = request.getSession(false);
        if (sesion == null) {
            return null;
        }
        String mensaje = (String) sesion.getAttribute(ATRIBUTO);
        if (mensaje != null) {
            sesion.removeAttribute(ATRIBUTO);
        }
        return mensaje;
    }
}
