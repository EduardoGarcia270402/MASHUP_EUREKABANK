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

## Estado del proyecto (integración del 2026-12-01)

Las tres partes están integradas en `main`:

- **Parte 1, banca (A):** cuentas, saldos, depósitos, retiros, movimientos y resumen en el panel.
- **Parte 1, conversión (C):** Frankfurter con timeout, un reintento y caché de una hora; aviso si la API no responde.
- **Parte 2, pagos QR (B):** alta de comercios con su QR, escaneo, pago transaccional con idempotencia, comprobante, historial y anulación (RF21) en `/admin/pagos`.
- **Parte 3, agencias (C):** API JSON `/api/agencias`, mapa con Leaflet y OpenStreetMap, geolocalización, rutas alternativas con OSRM y administración de agencias.

**Pruebas ejecutadas** contra Payara 7 (JDK 25) y MySQL 8.4 cargado con los scripts de `database/`: 59 de 59 pasan.

- **Banca:** CP01–CP08, más el 403 a una cuenta ajena y a un POST sin CSRF.
- **Conversión:** API01–API04, API06 e INT04, contra Frankfurter real.
- **Agencias:** API con 5 activas y sin la inactiva, 401 sin sesión, 403 para un cliente en `/admin/agencias`, alta desde el admin.
- **Pagos QR:**
  - QR01–QR16, con QR14 forzando un fallo real en el crédito mediante un trigger.
  - La prueba integral (2 700,00 → 2 654,50 y 1 000,00 → 1 045,50, un pago y dos movimientos).
  - La anulación (RF21) y el alta de un comercio con tildes.

**Revisado en el navegador:** panel, mapa con rutas de OSRM y pantalla de pago QR.

**Verificado contra AWS RDS (2026-12-01):** `/salud` en OK, login de `jperez`, saldos y 5 agencias activas. Solo lecturas; las pruebas que cambian saldos se corrieron en una base local.

**No probado todavía:**
- API05 / INT03 (Frankfurter caída): el código lo maneja, pero no se simuló la caída.
- La cámara desde un celular por HTTPS (puerto 8181).
- Payara 6.
- Si Maven falla en `clean` por un archivo bloqueado de `target`, cierra NetBeans o cualquier Payara que use el proyecto y repite. Compilar sin `clean` deja clases viejas en el WAR.

## Decisiones técnicas que difieren del enunciado

- **`hibernate.cfg.xml` en lugar de `META-INF/persistence.xml`.** Payara procesa por su cuenta cualquier `persistence.xml` al desplegar y, con Hibernate dentro del WAR, el despliegue falla (`ClassCircularityError ... CorePrefixFilter`). Con `hibernate.cfg.xml`, Payara no interviene. El código sigue usando solo la API JPA (`EntityManager`, JPQL, `LockModeType`), porque en Hibernate 6 `SessionFactory` es un `EntityManagerFactory`.
- **`VARCHAR` en lugar de `CHAR(n)` y `ENUM`** en el SQL. Con `hbm2ddl.auto=validate`, Hibernate rechaza esas columnas cuando la entidad usa `String`.
- **`fallbackToSystemKeyStore=false` en la URL de la base** (lo agrega `JpaUtil` solo). Payara fija su propio keystore para toda la JVM y, sin esta opción, el driver de MySQL se lo presenta a AWS RDS como certificado de cliente; RDS responde `unknown_ca` y `/salud` da `ERROR`. Con MySQL local no se nota. Verificado contra RDS el 2026-12-01.
- **Credenciales fuera del código** (`db.properties` ignorado por git), como recomienda el propio enunciado.
- **Datos de prueba unificados.** El enunciado usa saldos distintos en cada parte (2 500 y 500); aquí hay un solo juego de datos para los tres módulos.
