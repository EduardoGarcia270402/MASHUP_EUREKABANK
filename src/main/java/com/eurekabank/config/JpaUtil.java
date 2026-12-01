package com.eurekabank.config;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;
import org.hibernate.cfg.Configuration;

/**
 * Único punto de acceso a la persistencia (config en hibernate.cfg.xml).
 * Nadie más debe crear otro EntityManagerFactory: abriría otro pool contra la BD.
 */
public final class JpaUtil {

    private static volatile EntityManagerFactory factory;

    private JpaUtil() {
    }

    public static EntityManager getEntityManager() {
        return getFactory().createEntityManager();
    }

    public static EntityManagerFactory getFactory() {
        if (factory == null) {
            synchronized (JpaUtil.class) {
                if (factory == null) {
                    // SessionFactory de Hibernate 6 ES un EntityManagerFactory de JPA:
                    // el resto del código usa solo la API estándar (EntityManager, JPQL, LockModeType).
                    Configuration cfg = new Configuration().configure("hibernate.cfg.xml");
                    leerConfiguracion().forEach(cfg::setProperty);
                    factory = cfg.buildSessionFactory();
                }
            }
        }
        return factory;
    }

    public static void close() {
        if (factory != null && factory.isOpen()) {
            factory.close();
        }
    }

    // Prioridad: variable de entorno > db.properties. Así RDS y MySQL local usan el mismo código.
    private static Map<String, String> leerConfiguracion() {
        Properties archivo = new Properties();
        try (InputStream in = JpaUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                archivo.load(in);
            }
        } catch (IOException e) {
            throw new IllegalStateException("No se pudo leer db.properties", e);
        }

        String url = valor("EUREKA_DB_URL", archivo, "db.url");
        String user = valor("EUREKA_DB_USER", archivo, "db.user");
        String password = valor("EUREKA_DB_PASSWORD", archivo, "db.password");
        if (url == null || user == null || password == null) {
            throw new IllegalStateException(
                "Falta configurar la BD: copie src/main/resources/db.properties.example como db.properties");
        }

        Map<String, String> props = new HashMap<>();
        props.put("hibernate.connection.url", sinCertificadoDeCliente(url));
        props.put("hibernate.connection.username", user);
        props.put("hibernate.connection.password", password);
        props.put("hibernate.show_sql", archivo.getProperty("db.showSql", "false"));
        return props;
    }

    // Payara fija su propio keystore para toda la JVM (javax.net.ssl.keyStore). Sin esta opcion el
    // driver se lo presenta a RDS como certificado de cliente y RDS corta el TLS con "unknown_ca".
    // Tiene que ir en la URL: como propiedad de Hibernate no llega al driver.
    private static String sinCertificadoDeCliente(String url) {
        if (url.contains("fallbackToSystemKeyStore")) {
            return url;
        }
        return url + (url.contains("?") ? "&" : "?") + "fallbackToSystemKeyStore=false";
    }

    private static String valor(String variableEntorno, Properties archivo, String clave) {
        String env = System.getenv(variableEntorno);
        return (env != null && !env.isBlank()) ? env : archivo.getProperty(clave);
    }
}
