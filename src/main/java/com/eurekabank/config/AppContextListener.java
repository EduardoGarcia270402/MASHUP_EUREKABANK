package com.eurekabank.config;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

@WebListener
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // Hibernate tarda unos segundos en arrancar. Se hace en segundo plano para que el primer
        // cliente en entrar no espere y para no retrasar el despliegue. Si la BD no responde,
        // JpaUtil reintenta en la siguiente petición.
        Thread precalentamiento = new Thread(() -> {
            try {
                JpaUtil.getFactory();
            } catch (RuntimeException e) {
                sce.getServletContext().log("No se pudo precalentar la conexión con la base de datos", e);
            }
        }, "eurekabank-precalentamiento");
        precalentamiento.setDaemon(true);
        precalentamiento.start();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // Sin esto, cada redeploy en Payara deja conexiones abiertas contra MySQL/RDS.
        JpaUtil.close();
    }
}
