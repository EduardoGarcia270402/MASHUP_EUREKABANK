# MASHUP EUREKABANK

Mashup web de EurekaBank: banca básica + conversión de monedas (Frankfurter), pagos con QR y localización de agencias con rutas (Leaflet + OpenStreetMap + OSRM).

Java 21 · Jakarta EE · Payara · Maven · Hibernate ORM 6.6 / JPA · MySQL (local y AWS RDS) · MVC con Servlets + JSP.

**Cómo nos repartimos el trabajo:** ver [INDICACIONES.md](INDICACIONES.md).

## Puesta en marcha (cada integrante, una sola vez)

1. Instalar JDK 21 (o superior), Apache NetBeans 21+, Payara 6 o 7 y MySQL 8.
2. Clonar el repositorio y abrirlo en NetBeans (`File > Open Project`, es un proyecto Maven).
3. Crear la base de datos local. En MySQL Workbench o en la consola `mysql`, como root, ejecutar en orden:
   - `database/01_esquema.sql`
   - `database/02_datos_prueba.sql`
   - `database/03_usuario_app.sql` (antes cambiar `CAMBIAR` por una contraseña propia)
4. Copiar `src/main/resources/db.properties.example` como `src/main/resources/db.properties` y poner la URL, el usuario `eureka_app` y la contraseña del paso 3. Este archivo está en `.gitignore`: **nunca se sube**.
5. En NetBeans: `Clean and Build` y luego `Run` sobre Payara.
6. Comprobar:
   - `http://localhost:8080/EurekaBankMashup/salud` debe responder `{"bd":"OK","clientes":5,"cuentas":6,"agencias":6}`.
   - `http://localhost:8080/EurekaBankMashup/` abre el login.

Para empezar de cero en local: `database/00_reset_local.sql` y luego los pasos 3.1 y 3.2 (solo local, **nunca** en RDS).

## Usuarios de prueba

Contraseña de todos: `Eureka2026*`

- `jperez`: cliente. Cuentas `22000012345` (USD 2 500, activa), `22000067890` (inactiva) y `22000011111` (EUR 300).
- `mlopez`: cliente. Cuenta `22000054321` (USD 800). Sirve para probar acceso a cuentas ajenas.
- `admin`: rol ADMIN (ve el menú de administración).

Comercios: Supermercado Los Andes (activo, cuenta `99000012345`, USD 1 000) y Farmacia El Sol (inactivo). Los códigos QR de prueba están en `02_datos_prueba.sql`.

## Lo que ya está hecho en `main`

- `pom.xml` con **todas** las dependencias del proyecto (incluye ZXing y Jackson).
- `database/`: esquema de las 8 tablas, datos de prueba y usuario de la aplicación.
- Las 8 entidades JPA en `com.eurekabank.model`.
- `JpaUtil`: único acceso a la persistencia. URL y credenciales desde `db.properties` o variables de entorno (`EUREKA_DB_URL`, `EUREKA_DB_USER`, `EUREKA_DB_PASSWORD`).
- Login con BCrypt, logout, dashboard, filtro de sesión (`/admin/*` solo ADMIN), token CSRF (`util/Csrf`) y contrato de sesión (`util/Sesion`).
- Plantilla común: `WEB-INF/views/fragmentos/header.jsp`, `footer.jsp` y `css/estilos.css`.
- `/salud`: prueba de conexión con MySQL.

Verificado el 2026-12-01: compila con Maven, despliega en Payara 7 (JDK 25) y Hibernate valida las 8 tablas contra MySQL 8.4. Probados `/salud`, el login (clave correcta, clave incorrecta, sin CSRF), la redirección sin sesión, el 403 de `/admin` para un cliente y el logout.

## Decisiones técnicas que difieren del enunciado

- **`hibernate.cfg.xml` en lugar de `META-INF/persistence.xml`.** Payara procesa por su cuenta cualquier `persistence.xml` al desplegar y, con Hibernate dentro del WAR, el despliegue falla (`ClassCircularityError ... CorePrefixFilter`). Con `hibernate.cfg.xml`, Payara no interviene. El código sigue usando solo la API JPA (`EntityManager`, JPQL, `LockModeType`), porque en Hibernate 6 `SessionFactory` es un `EntityManagerFactory`.
- **`VARCHAR` en lugar de `CHAR(n)` y `ENUM`** en el SQL. Con `hbm2ddl.auto=validate`, Hibernate rechaza esas columnas cuando la entidad usa `String`.
- **Credenciales fuera del código** (`db.properties` ignorado por git), como recomienda el propio enunciado.
- **Datos de prueba unificados.** El enunciado usa saldos distintos en cada parte (2 500 y 500); aquí hay un solo juego de datos para los tres módulos.
