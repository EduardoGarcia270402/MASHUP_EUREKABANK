package com.eurekabank.config;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

@WebListener
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // Sin esto, cada redeploy en Payara deja conexiones abiertas contra MySQL/RDS.
        JpaUtil.close();
    }
}
