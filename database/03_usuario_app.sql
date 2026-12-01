-- =====================================================================
-- Usuario de la aplicación con permisos limitados (el enunciado pide no
-- usar el administrador de RDS desde Java). Ejecutar con root/admin.
-- Cambiar 'CAMBIAR' por una contraseña real y ponerla en db.properties.
-- =====================================================================
CREATE USER IF NOT EXISTS 'eureka_app'@'%' IDENTIFIED BY 'CAMBIAR';
GRANT SELECT, INSERT, UPDATE, DELETE ON eurekabank_db.* TO 'eureka_app'@'%';
FLUSH PRIVILEGES;
