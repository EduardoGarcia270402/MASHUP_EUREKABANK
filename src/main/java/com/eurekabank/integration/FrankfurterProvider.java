package com.eurekabank.integration;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.IOException;
import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Locale;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/** Cliente HTTP de Frankfurter, con timeout, un reintento y caché de una hora. */
public class FrankfurterProvider implements ExchangeRateProvider {

    private static final Duration TIMEOUT = Duration.ofSeconds(5);
    private static final Duration VIDA_CACHE = Duration.ofHours(1);
    private static final String ENDPOINT = "https://api.frankfurter.dev/v2/rate/";
    private final HttpClient cliente;
    private final ObjectMapper json;
    private final ConcurrentMap<String, EntradaCache> cache = new ConcurrentHashMap<>();

    public FrankfurterProvider() {
        this(HttpClient.newBuilder().connectTimeout(TIMEOUT).build(), new ObjectMapper());
    }

    FrankfurterProvider(HttpClient cliente, ObjectMapper json) {
        this.cliente = cliente;
        this.json = json;
    }

    @Override
    public ExchangeRate obtenerTasa(String origen, String destino) {
        String base = moneda(origen);
        String quote = moneda(destino);
        if (base.equals(quote)) {
            return new ExchangeRate(base, quote, BigDecimal.ONE, LocalDate.now());
        }
        String clave = base + ":" + quote;
        EntradaCache guardada = cache.get(clave);
        if (guardada != null && guardada.expira().isAfter(Instant.now())) return guardada.tasa();

        TasaNoDisponibleException ultimoError = null;
        for (int intento = 0; intento < 2; intento++) {
            try {
                ExchangeRate tasa = solicitar(base, quote);
                cache.put(clave, new EntradaCache(tasa, Instant.now().plus(VIDA_CACHE)));
                return tasa;
            } catch (TasaNoDisponibleException e) {
                ultimoError = e;
            }
        }
        throw ultimoError;
    }

    private ExchangeRate solicitar(String origen, String destino) {
        URI uri = URI.create(ENDPOINT + origen.toLowerCase(Locale.ROOT) + "/" + destino.toLowerCase(Locale.ROOT));
        HttpRequest request = HttpRequest.newBuilder(uri).timeout(TIMEOUT)
                .header("Accept", "application/json").GET().build();
        try {
            HttpResponse<String> response = cliente.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                throw new TasaNoDisponibleException("Frankfurter respondió con estado " + response.statusCode());
            }
            JsonNode body = json.readTree(response.body());
            JsonNode rateNode = body.get("rate");
            JsonNode dateNode = body.get("date");
            if (rateNode == null || !rateNode.isNumber() || dateNode == null || !dateNode.isTextual()) {
                throw new TasaNoDisponibleException("La respuesta de Frankfurter no contiene tasa y fecha válidas.");
            }
            BigDecimal rate = rateNode.decimalValue();
            if (rate.signum() <= 0) throw new TasaNoDisponibleException("La tasa recibida no es válida.");
            return new ExchangeRate(origen, destino, rate, LocalDate.parse(dateNode.asText()));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new TasaNoDisponibleException("Se interrumpió la consulta de tasas.", e);
        } catch (IOException | RuntimeException e) {
            if (e instanceof TasaNoDisponibleException t) throw t;
            throw new TasaNoDisponibleException("No fue posible consultar Frankfurter.", e);
        }
    }

    private static String moneda(String valor) {
        if (valor == null || !valor.matches("(?i)[A-Z]{3}")) {
            throw new IllegalArgumentException("Selecciona un código de moneda válido.");
        }
        return valor.toUpperCase(Locale.ROOT);
    }

    private record EntradaCache(ExchangeRate tasa, Instant expira) {
    }
}
