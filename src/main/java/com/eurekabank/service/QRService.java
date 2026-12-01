package com.eurekabank.service;

import com.eurekabank.model.CodigoQR;
import com.eurekabank.model.Establecimiento;
import com.eurekabank.repository.CodigoQRRepository;
import java.time.LocalDateTime;

public class QRService {

    public static final String PREFIJO = "EUREKABANK|PAY|";

    private final CodigoQRRepository codigoQRRepository = new CodigoQRRepository();

    public record QRValido(CodigoQR qr, Establecimiento establecimiento) {
    }

    public QRValido validarContenido(String contenidoQR) {
        if (contenidoQR == null || !contenidoQR.startsWith(PREFIJO)) {
            throw new PagoException("El código QR no es válido.");
        }
        String token = contenidoQR.substring(PREFIJO.length()).trim();
        if (token.isEmpty()) {
            throw new PagoException("El código QR no es válido.");
        }
        CodigoQR qr = codigoQRRepository.buscarPorToken(token)
            .orElseThrow(() -> new PagoException("El código QR no es válido."));
        Establecimiento establecimiento = qr.getEstablecimiento();
        verificarVigente(qr, establecimiento);
        return new QRValido(qr, establecimiento);
    }

    public void verificarVigente(CodigoQR qr, Establecimiento establecimiento) {
        if (!"ACTIVO".equals(qr.getEstado())) {
            throw new PagoException("El código QR no está activo.");
        }
        if (qr.getFechaExpiracion() != null && qr.getFechaExpiracion().isBefore(LocalDateTime.now())) {
            throw new PagoException("El código QR ha expirado.");
        }
        if (!"ACTIVO".equals(establecimiento.getEstado())) {
            throw new PagoException("El comercio no está disponible para recibir pagos.");
        }
    }
}
