package com.eurekabank.util;

import jakarta.servlet.http.HttpSession;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.UUID;

/**
 * Clave de idempotencia del pago QR. Se genera en el servidor al mostrar la confirmación
 * y queda en la sesión ligada al contenido del QR. Solo se acepta el POST que la devuelve.
 */
public final class Idempotencia {

    private static final String ATRIBUTO_CLAVE = "pagoQR.claveIdempotencia";
    private static final String ATRIBUTO_QR = "pagoQR.contenidoQR";

    private Idempotencia() {
    }

    public static String generar(HttpSession session, String contenidoQR) {
        String clave = UUID.randomUUID().toString();
        session.setAttribute(ATRIBUTO_CLAVE, clave);
        session.setAttribute(ATRIBUTO_QR, contenidoQR);
        return clave;
    }

    public static boolean esValida(HttpSession session, String contenidoQR, String recibida) {
        if (session == null || contenidoQR == null || recibida == null) {
            return false;
        }
        String esperada = (String) session.getAttribute(ATRIBUTO_CLAVE);
        String qrEsperado = (String) session.getAttribute(ATRIBUTO_QR);
        return esperada != null && qrEsperado != null
            && MessageDigest.isEqual(esperada.getBytes(StandardCharsets.UTF_8), recibida.getBytes(StandardCharsets.UTF_8))
            && MessageDigest.isEqual(qrEsperado.getBytes(StandardCharsets.UTF_8), contenidoQR.getBytes(StandardCharsets.UTF_8));
    }
}
