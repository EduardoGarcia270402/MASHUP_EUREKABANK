package com.eurekabank.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

/**
 * Token CSRF por sesión. En cada formulario POST:
 *   <input type="hidden" name="csrf" value="${sessionScope.csrf}">
 * y en el servlet, antes de procesar:
 *   if (!Csrf.esValido(request)) { response.sendError(403); return; }
 */
public final class Csrf {

    public static final String ATRIBUTO = "csrf";
    private static final SecureRandom RANDOM = new SecureRandom();

    private Csrf() {
    }

    public static String token(HttpSession session) {
        String token = (String) session.getAttribute(ATRIBUTO);
        if (token == null) {
            byte[] bytes = new byte[32];
            RANDOM.nextBytes(bytes);
            token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
            session.setAttribute(ATRIBUTO, token);
        }
        return token;
    }

    public static boolean esValido(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return false;
        }
        String esperado = (String) session.getAttribute(ATRIBUTO);
        String recibido = request.getParameter(ATRIBUTO);
        return esperado != null && recibido != null
            && MessageDigest.isEqual(esperado.getBytes(StandardCharsets.UTF_8),
                                     recibido.getBytes(StandardCharsets.UTF_8));
    }
}
