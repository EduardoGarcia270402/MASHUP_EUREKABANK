package com.eurekabank.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * Contrato de sesión compartido por los tres módulos.
 * Usar SIEMPRE estas constantes/métodos; no inventar otros nombres de atributo.
 */
public final class Sesion {

    public static final String ID_CLIENTE = "idCliente";
    public static final String ID_USUARIO = "idUsuario";
    public static final String USERNAME = "username";
    public static final String NOMBRE = "nombreCliente";
    public static final String ROL = "rol";

    public static final String ROL_CLIENTE = "CLIENTE";
    public static final String ROL_ADMIN = "ADMIN";

    private Sesion() {
    }

    public static Long idCliente(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        return s == null ? null : (Long) s.getAttribute(ID_CLIENTE);
    }

    public static String rol(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        return s == null ? null : (String) s.getAttribute(ROL);
    }

    public static boolean esAdmin(HttpServletRequest request) {
        return ROL_ADMIN.equals(rol(request));
    }
}
