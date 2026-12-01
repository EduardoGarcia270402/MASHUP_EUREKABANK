package com.eurekabank.service;

import com.eurekabank.dto.ConversionResultado;
import com.eurekabank.dto.CuentaConversionDTO;
import com.eurekabank.integration.ExchangeRateProvider;
import com.eurekabank.integration.FrankfurterProvider;
import com.eurekabank.integration.TasaNoDisponibleException;
import com.eurekabank.repository.ConversionRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.Set;

public class ConversionService {

    private static final System.Logger LOG = System.getLogger(ConversionService.class.getName());

    private static final Set<String> MONEDAS_ADMITIDAS = Set.of(
            "USD", "EUR", "GBP", "JPY", "CAD", "MXN", "AUD", "CHF", "BRL", "CNY");
    private final ConversionRepository repositorio;
    private final ExchangeRateProvider proveedor;

    public ConversionService() {
        this(new ConversionRepository(), new FrankfurterProvider());
    }

    ConversionService(ConversionRepository repositorio, ExchangeRateProvider proveedor) {
        this.repositorio = repositorio;
        this.proveedor = proveedor;
    }

    public List<CuentaConversionDTO> listarCuentas(Long idCliente) {
        return repositorio.listarActivas(idCliente);
    }

    public ConversionResultado convertir(Long idCliente, Long idCuenta, String destino) {
        CuentaConversionDTO cuenta = repositorio.buscarActivaDeCliente(idCuenta, idCliente);
        if (cuenta == null) throw new SecurityException("No puedes consultar esa cuenta.");
        String monedaDestino = validarMoneda(destino);
        BigDecimal saldo = cuenta.getSaldo().setScale(2, RoundingMode.HALF_EVEN);
        String origen = cuenta.getMoneda().toUpperCase(java.util.Locale.ROOT);
        if (origen.equals(monedaDestino)) {
            return new ConversionResultado(cuenta.getNumeroCuenta(), saldo, origen, monedaDestino,
                    BigDecimal.ONE, null, saldo, true);
        }
        try {
            ExchangeRateProvider.ExchangeRate tasa = proveedor.obtenerTasa(origen, monedaDestino);
            BigDecimal convertido = saldo.multiply(tasa.tasa()).setScale(2, RoundingMode.HALF_EVEN);
            return new ConversionResultado(cuenta.getNumeroCuenta(), saldo, origen, monedaDestino,
                    tasa.tasa(), tasa.fecha(), convertido, true);
        } catch (TasaNoDisponibleException e) {
            LOG.log(System.Logger.Level.WARNING, "Frankfurter no respondió; se conserva el saldo original.", e);
            return new ConversionResultado(cuenta.getNumeroCuenta(), saldo, origen, monedaDestino,
                    null, null, saldo, false);
        }
    }

    private static String validarMoneda(String codigo) {
        if (codigo == null) throw new IllegalArgumentException("Selecciona una moneda destino.");
        String moneda = codigo.trim().toUpperCase(java.util.Locale.ROOT);
        if (!MONEDAS_ADMITIDAS.contains(moneda)) {
            throw new IllegalArgumentException("La moneda seleccionada no está disponible.");
        }
        return moneda;
    }
}
