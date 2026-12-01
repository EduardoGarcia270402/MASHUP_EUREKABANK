# Indicaciones para el equipo

Escriban su nombre junto a su letra:

- **Integrante A (Banca):** ____________________
- **Integrante B (Pagos QR):** ____________________
- **Integrante C (Agencias y rutas + Conversión):** ____________________

`main` ya trae todo lo compartido: dependencias, base de datos, entidades, login, sesión, CSRF y plantilla. Por eso **los tres empiezan el mismo día y en paralelo**; nadie espera a nadie. Primero sigan la sección "Puesta en marcha" del [README](README.md) y comprueben que `/salud` responde `OK`.

---

## 1. Reglas comunes (para los tres)

### 1.1 Flujo de ramas

1. Nadie trabaja directo en `main`. Cada uno crea su rama desde `main`:
   ```
   git switch main
   git pull
   git switch -c feature/<su-rama>
   ```
2. Hagan commits pequeños y súbanlos seguido: `git push -u origin feature/<su-rama>`.
3. **Cada mañana** traigan lo nuevo de `main` a su rama, para ver los conflictos cuando todavía son chicos:
   ```
   git fetch origin
   git merge origin/main
   ```
4. Cuando una parte funcione (no esperen al final), abran un **Pull Request** hacia `main`. **Otro integrante lo revisa** antes de hacer merge:
   - compila (`Clean and Build`),
   - despliega en Payara,
   - prueba la funcionalidad con `jperez`,
   - no tocó archivos de otro módulo.
5. Después del merge, los demás hacen el paso 3.

### 1.2 Archivos compartidos: no se tocan sin avisar

Estos archivos son de todos. Si necesitan cambiarlos, háganlo en un PR **pequeño y separado**, y avisen al grupo:

- `pom.xml`: ya tiene todas las dependencias. No debería hacer falta tocarlo.
- `src/main/resources/hibernate.cfg.xml`: solo se agrega un `<mapping>` si se crea una entidad nueva.
- `database/01_esquema.sql` y `database/02_datos_prueba.sql`: los datos nuevos van **al final**. No se cambian los IDs existentes, porque las pruebas de los tres módulos dependen de ellos.
- `util/Sesion.java`, `util/Csrf.java`, `filter/AutenticacionFilter.java`, `config/JpaUtil.java`.
- `WEB-INF/views/fragmentos/header.jsp`, `footer.jsp`, `css/estilos.css`. Los enlaces del menú ya están puestos para los tres módulos.

Si un cambio de esquema es necesario (por ejemplo, una columna nueva), créenlo como script nuevo: `database/04_<descripcion>.sql`. No editen el 01, porque quien ya tiene su BD montada no se enteraría.

### 1.3 Cada módulo en sus propios archivos

- Java en los paquetes de siempre (`controller`, `service`, `repository`, `integration`), con nombres de clase propios de su módulo.
- Vistas en su carpeta: `WEB-INF/views/banca/`, `WEB-INF/views/qr/`, `WEB-INF/views/agencias/`, `WEB-INF/views/admin/`.
- CSS y JS propios: `css/banca.css`, `css/qr.css`, `css/mapa.css`, `js/qr.js`, `js/mapa.js`.

Así, dos personas casi nunca editan el mismo archivo.

### 1.4 Contratos que todos usan

**Sesión.** El login (ya hecho) deja en la sesión los siguientes datos. Léanlos con `util/Sesion`:

```java
Long idCliente = Sesion.idCliente(request);   // cliente autenticado
boolean admin  = Sesion.esAdmin(request);
```

Nunca reciban `idCliente` por parámetro ni por URL: siempre se toma de la sesión.

**Seguridad de rutas.** El filtro ya bloquea a quien no tiene sesión, y `/admin/*` exige rol ADMIN. Lo que **sí** debe hacer cada módulo es verificar que el recurso pedido sea del cliente en sesión: una cuenta, un pago o un comprobante. Si no lo es, se responde `403`.

**CSRF.** Todo formulario `POST` lleva el token:

```jsp
<input type="hidden" name="csrf" value="${sessionScope.csrf}">
```

Y todo `doPost` empieza así:

```java
if (!Csrf.esValido(request)) { response.sendError(403); return; }
```

**XSS.** En los JSP, todo dato que venga de la BD o del usuario se imprime con `<c:out value="${...}"/>`, nunca con `${...}` suelto dentro del HTML.

**Plantilla de vista.** Usen esto en cada JSP:

```jsp
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Mis cuentas"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
   ... contenido ...
<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
```

Las vistas van dentro de `WEB-INF/views/...` (no accesibles directamente) y se muestran desde el servlet con `request.getRequestDispatcher("/WEB-INF/views/...").forward(request, response)`.

**Persistencia.** Siempre a través de `JpaUtil`. Nunca creen otro `EntityManagerFactory`, ni `Persistence.createEntityManagerFactory`. Patrón de lectura:

```java
EntityManager em = JpaUtil.getEntityManager();
try {
    return em.createQuery("SELECT c FROM Cuenta c WHERE c.cliente.idCliente = :id", Cuenta.class)
             .setParameter("id", idCliente)
             .getResultList();
} finally {
    em.close();
}
```

Patrón de escritura con transacción (depósitos, retiros, pagos):

```java
EntityManager em = JpaUtil.getEntityManager();
EntityTransaction tx = em.getTransaction();
try {
    tx.begin();
    Cuenta cuenta = em.find(Cuenta.class, idCuenta, LockModeType.PESSIMISTIC_WRITE);
    // validar, modificar saldo, persistir Movimiento...
    tx.commit();
} catch (RuntimeException e) {
    if (tx.isActive()) tx.rollback();
    throw e;
} finally {
    em.close();
}
```

**Dinero.** Siempre `BigDecimal`, nunca `double`. Comparen con `compareTo`, no con `equals`. Redondeo: `setScale(2, RoundingMode.HALF_EVEN)`.

**Consultas.** Solo JPQL con parámetros (`:nombre`). Nunca concatenen texto del usuario en una consulta: es SQL Injection.

**Errores.** No muestren al usuario el mensaje de la excepción ni el stack trace. Muestren un texto amigable y registren el detalle con `log("...", e)`.

### 1.5 Datos de prueba (los mismos para todos)

Contraseña de todos los usuarios: `Eureka2026*`

**Usuarios**
- `jperez`: CLIENTE, `idCliente` 1.
- `mlopez`: CLIENTE, `idCliente` 3.
- `admin`: ADMIN, `idCliente` 4.

**Cuentas**
- id 1, `22000012345`: de Juan, USD 2 500,00, ACTIVA.
- id 2, `99000012345`: de Supermercado Los Andes, USD 1 000,00, ACTIVA (receptora QR).
- id 3, `22000067890`: de Juan, USD 0,00, **INACTIVA**.
- id 4, `22000054321`: de María, USD 800,00, ACTIVA (cuenta ajena para Juan).
- id 5, `22000011111`: de Juan, **EUR** 300,00, ACTIVA.
- id 6, `99000067890`: de Farmacia El Sol, USD 0,00, ACTIVA (comercio inactivo).

**Códigos QR.** El contenido del QR es `EUREKABANK|PAY|<token>`.
- `a3f15d8e-9a21-4e72-8d51-3c7f6b2a91d0`: válido (Los Andes).
- `5b0c6f3e-2d4a-4c1b-9e8f-7a6b5c4d3e21`: inactivo.
- `9e8d7c6b-5a4f-4e3d-8c2b-1a0f9e8d7c6b`: expirado.
- `c1d2e3f4-a5b6-4c7d-8e9f-0a1b2c3d4e5f`: de un comercio inactivo.

**Agencias.** Seis registros: AGE001–AGE005 activas y AGE006 inactiva.

Si una prueba cambia saldos, la forma de volver al estado inicial en local es: `00_reset_local.sql`, luego `01` y luego `02`.

### 1.6 Base de datos local y RDS

- **Desarrollo diario:** MySQL local de cada uno, con los scripts del repositorio. Así nadie se bloquea por AWS.
- **AWS RDS:** una sola instancia para todo el grupo, que crea A (sección 2.1). Se usa para probar la integración y para la presentación: basta con cambiar `db.properties` y no hace falta tocar código.
- Nunca pongan credenciales de RDS en el repositorio, en un commit ni en un PR.

### 1.7 Cuándo se considera "terminado"

Cada tarea está terminada cuando:

1. Compila sin errores (`Clean and Build`).
2. Despliega en Payara y `/salud` sigue en `OK`.
3. Pasan **todos** los casos de prueba de la tabla del enunciado que le corresponden (listados en su sección). Guarden una captura de cada uno en la descripción del PR.
4. Está en `main` mediante un PR revisado por otro integrante.

---

## 2. Integrante A: Banca (Parte 1)

**Rama:** `feature/banca`
**Requisitos:** RF02, RF03, RF04, RF05, RF06, RF07, RF10 (RF01, el login, ya está hecho).
**Rúbrica relacionada:** POO, Hibernate/JPA, MVC, reglas de negocio, interfaz.

### 2.1 Primera tarea (día 1): AWS RDS para el grupo

Crear la instancia siguiendo la sección "CREAR LA BASE DE DATOS MYSQL EN LA NUBE" del enunciado:

- Identificador `eurekabank-mysql`, plantilla **Free tier**, instancia pequeña.
- En el grupo de seguridad, la regla de entrada al puerto 3306 permite **solo las IP públicas** de los tres integrantes. Nunca `0.0.0.0/0`.
- Ejecutar en RDS `01_esquema.sql`, `02_datos_prueba.sql` y `03_usuario_app.sql`, este último con una contraseña robusta.
- Pasar el endpoint y la contraseña de `eureka_app` al grupo **por mensaje privado**, nunca por el repositorio.
- Detener la instancia cuando no se use, para no consumir horas de la capa gratuita.

### 2.2 Archivos a crear

```
repository/CuentaRepository.java
repository/MovimientoRepository.java
service/CuentaService.java                    (o interfaz + implementación)
controller/CuentaServlet.java                 @WebServlet("/cuentas")
controller/MovimientoServlet.java             @WebServlet("/movimientos")
WEB-INF/views/banca/cuentas.jsp
WEB-INF/views/banca/movimientos.jsp
css/banca.css                                 (opcional)
```

Modificar solo:
- `DashboardServlet.java`: agregar el resumen de cuentas.
- `dashboard.jsp`: solo en la zona marcada "Integrante A".

### 2.3 Funcionalidad

**1. `GET /cuentas`:** lista las cuentas del cliente en sesión (número, tipo, moneda, saldo, estado), cada una con enlace a sus movimientos.

**2. `GET /movimientos?idCuenta=N`:**
- Primero verifica que la cuenta pertenezca a `Sesion.idCliente(request)`. Si no, responde `403`. Esto lo pide el enunciado como "corrección necesaria".
- Muestra los movimientos ordenados por fecha descendente (tipo, valor, fecha, descripción, saldo resultante).
- Incluye el formulario de depósito y retiro de esa cuenta.

**3. `POST /movimientos`** (parámetros: `csrf`, `idCuenta`, `tipo` = `DEPOSITO` o `RETIRO`, `valor`):
- Valida el token CSRF.
- Valida que la cuenta sea del cliente en sesión.
- Ejecuta la operación en `CuentaService` con transacción y `LockModeType.PESSIMISTIC_WRITE`.
- Cada operación crea un `Movimiento` con `saldoResultante`.
- Al terminar, aplica PRG (Post/Redirect/Get): redirige a `/movimientos?idCuenta=N&resultado=ok` (o `=error` con el motivo) para que un F5 no repita la operación.

**4. Reglas de negocio en `CuentaService`** (nunca en el servlet ni en el JSP):
- El valor debe ser mayor que 0. Un texto no numérico se rechaza.
- La cuenta debe existir y estar `ACTIVA`.
- En un retiro, el saldo debe ser mayor o igual al valor.
- Use excepciones propias, por ejemplo `OperacionBancariaException extends RuntimeException`, con mensajes claros.

**5. Corrección del enunciado.** El enunciado pone `NumberFormatException | IllegalArgumentException` en un mismo multi-catch, y eso **no compila**: la primera hereda de la segunda. Use solo `catch (IllegalArgumentException e)`.

**6. POO (se califica).**
- Interfaz `CuentaService` con su implementación `CuentaServiceImpl`.
- Opcional: una estrategia polimórfica para validar operaciones, como una interfaz `OperacionBancaria` con `Deposito` y `Retiro`. El enunciado pide **no** usar herencia artificial.

**7. Dashboard.** En `DashboardServlet`, poner en el request la lista de cuentas del cliente y mostrar el saldo total por moneda.

### 2.4 Casos de prueba que debe pasar (Tabla 13 del enunciado)

Todos con `jperez`, cuenta 1 (saldo inicial USD 2 500).

- **CP01** Consultar saldo: USD 2 500,00.
- **CP02** Depositar 500: USD 3 000,00.
- **CP03** Retirar 300: USD 2 700,00.
- **CP04** Retirar 5 000: rechazado, el saldo no cambia.
- **CP05** Depositar -100: rechazado.
- **CP06** Retirar 0: rechazado.
- **CP07** Operar una cuenta inexistente (`idCuenta=999`): rechazado.
- **CP08** Operar la cuenta 3 (INACTIVA): rechazado.
- **Extra:** `jperez` intenta ver `/movimientos?idCuenta=4` (cuenta de María): `403`.

---

## 3. Integrante B: Pagos con QR (Parte 2)

**Rama:** `feature/pagos-qr`
**Requisitos:** RF11 a RF21.
**Rúbrica relacionada:** generación y lectura de QR (10) y procesamiento transaccional (15, el criterio con más puntos).

B **no depende** del trabajo de A. `PagoService` hace su propio débito y crédito sobre las entidades `Cuenta` y `Movimiento`, que ya existen en `main`.

### 3.1 Archivos a crear

```
integration/QRGenerator.java                     ZXing -> PNG
repository/EstablecimientoRepository.java
repository/CodigoQRRepository.java
repository/PagoRepository.java
service/QRService.java
service/PagoService.java
controller/EstablecimientoAdminServlet.java      @WebServlet("/admin/establecimientos")
controller/QRServlet.java                        @WebServlet("/admin/qr/imagen")
controller/PagoQRServlet.java                    @WebServlet("/pago/qr")
controller/ConfirmarPagoServlet.java             @WebServlet("/pago/confirmar")
controller/ComprobanteServlet.java               @WebServlet("/pago/comprobante")
controller/HistorialPagosServlet.java            @WebServlet("/pagos/historial")
controller/AdminPagosServlet.java                @WebServlet("/admin/pagos")
WEB-INF/views/qr/pago-qr.jsp
WEB-INF/views/qr/confirmar-pago.jsp
WEB-INF/views/qr/comprobante.jsp
WEB-INF/views/qr/historial-pagos.jsp
WEB-INF/views/admin/establecimientos.jsp
css/qr.css
js/qr.js
```

El enunciado tiene dos servlets casi iguales, `/pago/qr` y `/pago-qr` (`MostrarPagoQRServlet`). **Use solo `/pago/qr`**: es la URL que ya tiene el menú.

### 3.2 Funcionalidad

**1. Administración** (`/admin/establecimientos`, solo ADMIN): RF11 y RF12.
- Lista los comercios y permite registrar uno nuevo con nombre, RUC y cuenta receptora (elegida entre cuentas `COMERCIAL` sin comercio asignado).
- Genera su código QR: crea un `CodigoQR` con `UUID.randomUUID()` y lo muestra como imagen desde `/admin/qr/imagen?id=N`.
- El QR contiene **solo** `EUREKABANK|PAY|<token>`: nunca cuentas, saldos ni datos personales.

**2. `GET /pago/qr`:** RF13. Pantalla de escaneo con `html5-qrcode`:
- Librería: `https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js`.
- Incluye un campo para escribir el código a mano, como alternativa cuando no hay cámara.

**3. `POST /pago/qr`** (parámetros: `csrf`, `contenidoQR`): RF14.
- Valida el prefijo `EUREKABANK|PAY|`.
- Busca el token y verifica: que exista, que el QR esté ACTIVO, que no haya expirado y que el comercio esté ACTIVO.
- Si todo está bien, muestra `confirmar-pago.jsp` con el **nombre del comercio**, que el cliente debe ver antes de pagar.

**4. Confirmar pago** (RF15–RF17): el cliente elige una de **sus** cuentas activas y escribe el importe.

**5. `POST /pago/confirmar`:** RF18. Todo dentro de **una sola transacción** en `PagoService`:
1. Validar CSRF.
2. Validar que la cuenta de origen sea del cliente en sesión.
3. Validar el importe en el servidor: mayor que 0 y con 2 decimales como máximo.
4. Volver a validar el QR y el comercio. No confíe en lo que se validó en el paso 3.
5. Bloquear **las dos** cuentas con `PESSIMISTIC_WRITE`, **siempre en orden de `idCuenta` ascendente** para evitar interbloqueos.
6. Verificar que ambas cuentas estén ACTIVAS, que tengan **la misma moneda** y que el saldo alcance.
7. Debitar al cliente y acreditar al comercio.
8. Crear dos `Movimiento`: `PAGO_QR_SALIDA` y `PAGO_QR_ENTRADA`, cada uno con su saldo resultante.
9. Crear el `Pago` con estado `COMPLETADO`, una referencia única (por ejemplo `PQR-20261201-XXXXXX`) y su `fechaPago`.
10. Hacer `commit`. Ante cualquier error, `rollback`: así no queda un débito sin su crédito.

**6. Idempotencia** (que un doble clic no pague dos veces):
- Al mostrar `confirmar-pago.jsp`, el **servidor** genera la clave (`UUID`) y la guarda en la sesión asociada a ese QR.
- El POST solo se acepta si la clave coincide con la de la sesión. Úsela como `clave_idempotencia`, que tiene restricción `UNIQUE` en la BD.
- Si llega repetida, se muestra el comprobante del pago ya hecho; no se crea otro pago.
- La clave nunca se toma tal cual llega del navegador.

**7. `GET /pago/comprobante?ref=...`:** RF19. Muestra referencia, fecha, comercio, cuenta de origen **enmascarada** (`******2345`), importe y estado. Si el pago no es del cliente en sesión, responde `403`.

**8. `GET /pagos/historial`:** RF20. Pagos del cliente en sesión, del más reciente al más antiguo, con enlace al comprobante.

**9. Anulación** (`/admin/pagos`, solo ADMIN): RF21. GET lista los pagos y POST anula uno.
- Revierte un pago `COMPLETADO`, en una transacción y con el mismo orden de bloqueo.
- Crea los movimientos `REVERSO_QR_ENTRADA` y `REVERSO_QR_SALIDA` (la columna `tipo` admite 20 caracteres) y deja el pago en estado `ANULADO`.
- Si el comercio ya no tiene saldo suficiente, se rechaza.

### 3.3 HTTPS para la cámara del celular

El navegador solo permite usar la cámara en `localhost` o en HTTPS.

- **En el PC:** `http://localhost:8080` funciona sin hacer nada.
- **Desde el celular:** use `https://<IP-del-PC>:8181/EurekaBankMashup/pago/qr`. Payara trae un certificado autofirmado: en el celular hay que aceptar la advertencia una vez. El celular debe estar en la misma red Wi-Fi y el firewall de Windows debe permitir el puerto 8181.

**Pruébenlo en la primera semana, no el día de la presentación.**

### 3.4 Casos de prueba que debe pasar (Tablas 26 a 29 del enunciado)

Con `jperez`:

- **QR01** Token `a3f15d8e-...`: muestra "Supermercado Los Andes".
- **QR02** Token inventado: rechazado.
- **QR03** Token `5b0c6f3e-...` (QR inactivo): rechazado.
- **QR04** Token `9e8d7c6b-...` (QR expirado): rechazado.
- **QR05 / QR06** Importe 45,50: continúa. Importe -10: rechazado.
- **QR07 / QR08** Pagar desde la cuenta 1: permitido. Pagar desde la cuenta 4 (de María, manipulando el formulario): rechazado.
- **QR09 / QR10** Pagar 45,50: procesado. Pagar 99 999: rechazado.
- **QR11** Token `c1d2e3f4-...` (Farmacia El Sol, inactiva): rechazado.
- **QR12** Pagar desde la cuenta 5 (EUR) a un comercio en USD: rechazado.
- **QR13** Enviar dos veces el mismo formulario (doble clic, o F5 tras el POST): un solo pago.
- **QR14** Error en el crédito: se revierte también el débito. Pruébelo forzando una excepción después del débito, en una rama de prueba.
- **QR15** El historial muestra los pagos.
- **QR16** `mlopez` abre el comprobante de un pago de Juan: `403`.

**Prueba integral (Tabla 27, adaptada a los datos del grupo):** Juan paga USD 45,50 a Los Andes. El resultado esperado:
- Cuenta 1: 2 500,00 → 2 454,50.
- Cuenta 2: 1 000,00 → 1 045,50.
- 1 registro en `pagos` y 2 movimientos (salida y entrada).

Compruébelo con las consultas SQL de la sección "COMPROBAR LA CONSISTENCIA DE LOS DATOS" del enunciado.

---

## 4. Integrante C: Agencias y rutas (Parte 3) + Conversión de monedas (Parte 1)

**Rama 1:** `feature/agencias-rutas`. **Rama 2** (después de hacer merge de la primera): `feature/conversion`.
**Requisitos:** las actividades de la Parte 3, más RF08 y RF09.
**Rúbrica relacionada:** Leaflet/OSM (15), OSRM (15), geolocalización (10), selección de ruta (10), servicio REST (10) e integración de la API REST de la Parte 1 (15).

### 4.1 Agencias y rutas: archivos a crear

```
repository/AgenciaRepository.java
service/AgenciaService.java
controller/AgenciaApiServlet.java          @WebServlet("/api/agencias")   -> JSON
controller/AgenciaVistaServlet.java        @WebServlet("/agencias")       -> JSP
controller/AgenciaAdminServlet.java        @WebServlet("/admin/agencias")
WEB-INF/views/agencias/agencias.jsp
WEB-INF/views/admin/agencias.jsp
css/mapa.css
js/mapa.js
```

**Corrección importante del enunciado:** su `AgenciaServlet` crea su propio `EntityManagerFactory` con `Persistence.createEntityManagerFactory`. **No lo copien así.** Los repositorios usan `JpaUtil.getEntityManager()`, como en la sección 1.4.

### 4.2 Agencias y rutas: funcionalidad

**1. `GET /api/agencias`:** devuelve un JSON con las agencias **ACTIVAS**.
- Campos: `idAgencia`, `codigo`, `nombre`, `direccion`, `ciudad`, `telefono`, `horario`, `servicios`, `latitud`, `longitud`.
- Serialice con Jackson (ya está en el `pom`) usando un **DTO** (`AgenciaDTO` o un `record`), no la entidad directa.
- `Content-Type: application/json;charset=UTF-8`.
- Sin sesión, responde `401` (lo hace el filtro).

**2. `GET /agencias`:** muestra `agencias.jsp`, con un panel a la izquierda (lista, selección y comparación de rutas) y el mapa a la derecha.
- Leaflet 1.9.4:
  - `https://unpkg.com/leaflet@1.9.4/dist/leaflet.css`
  - `https://unpkg.com/leaflet@1.9.4/dist/leaflet.js`
- Capa de OpenStreetMap con su atribución.
- Para llamar a la API desde `mapa.js`, use la URL `${pageContext.request.contextPath}/api/agencias`. Pásela al JS con un atributo `data-` en el HTML; no la escriba fija.

**3. Geolocalización:** `navigator.geolocation.getCurrentPosition`.
- Si el usuario niega el permiso o hay error, debe poder hacer clic en el mapa para elegir su ubicación a mano.
- Solo funciona en `localhost` o HTTPS (igual que la cámara, ver 3.3).

**4. Rutas con OSRM:**

```
https://router.project-osrm.org/route/v1/driving/{lonOrigen},{latOrigen};{lonDestino},{latDestino}?alternatives=true&overview=full&geometries=geojson&steps=true
```

- **Ojo:** OSRM recibe **longitud,latitud** (al revés que Leaflet).
- Dibuje todas las alternativas, con la seleccionada resaltada.
- Calcule y marque la **más rápida** (menor `duration`) y la **más corta** (menor `distance`). A veces OSRM devuelve una sola ruta: en ese caso es las dos cosas a la vez.
- Muestre la distancia en km y el tiempo en minutos de cada una, más las instrucciones paso a paso de la ruta elegida (`legs[0].steps`).
- Maneje el error si OSRM no responde: muestre un mensaje, sin que la página se rompa.

**5. Agencia más cercana:** opcional, pero suma. Ordene la lista por distancia en línea recta (fórmula de Haversine) desde la ubicación del cliente.

**6. Administración** (`/admin/agencias`, solo ADMIN):
- Listar, registrar y activar o desactivar agencias.
- Validar latitud entre -90 y 90, longitud entre -180 y 180, y que el código no se repita.

**7. Seguridad en JS:** para mostrar datos de agencias en el HTML use `textContent`, no `innerHTML` con texto de la BD.

### 4.3 Agencias y rutas: casos de prueba

- `/api/agencias` con sesión devuelve 5 agencias; AGE006 (inactiva) **no** aparece.
- `/api/agencias` sin sesión: `401`.
- El mapa muestra 5 marcadores con su información.
- Al aceptar la ubicación, aparece el marcador del cliente. Al negarla, se puede elegir en el mapa.
- Elegir AGE005 Sangolquí desde el centro de Quito: varias rutas, con la más rápida y la más corta marcadas, distancia y tiempo.
- OSRM caído (simúlelo cambiando la URL): mensaje de error controlado.
- El admin crea AGE007: aparece en el mapa al recargar. `jperez` entrando a `/admin/agencias`: `403`.

### 4.4 Conversión de monedas: archivos a crear (rama `feature/conversion`)

```
integration/ExchangeRateProvider.java      interfaz (polimorfismo, lo pide el enunciado)
integration/FrankfurterProvider.java       implementación con java.net.http.HttpClient
integration/TasaNoDisponibleException.java
service/ConversionService.java
controller/ConversionServlet.java          @WebServlet("/conversion")
WEB-INF/views/banca/conversion.jsp
```

### 4.5 Conversión de monedas: funcionalidad

**1. La API.** URL comprobada el 2026-12-01 (devolvió `{"date":"2026-12-01","base":"USD","quote":"EUR","rate":0.91653}`):

```
https://api.frankfurter.dev/v2/rate/{origen}/{destino}
```

Lea `rate` como `BigDecimal` con Jackson (`decimalValue()`).

**2. `FrankfurterProvider`:**
- Timeout de conexión y de respuesta de 5 segundos.
- Si el código HTTP no es 200, o la respuesta está mal formada, lanza `TasaNoDisponibleException`.
- Como máximo un reintento.

**3. Caché en memoria** (`ConcurrentHashMap`) por par de monedas, válida 1 hora. Las tasas cambian una vez al día, así que evita llamar a la API en cada recarga.

**4. `GET /conversion`:** formulario con las cuentas del cliente y las monedas destino (USD, EUR, GBP, JPY, CAD, MXN…). Este es el `doGet` que el enunciado dice que falta.

**5. `POST /conversion`:**
- Valida CSRF y que la cuenta sea del cliente.
- Muestra el saldo original, la tasa, la **fecha de la tasa** y el saldo convertido (`BigDecimal`, redondeo `HALF_EVEN` a 2 decimales).
- La conversión es solo informativa: **no modifica saldos**.

**6. Monedas iguales** (USD → USD): devuelve el mismo importe sin llamar a la API.

**7. API caída:** muestra el saldo igual, con el aviso "No fue posible obtener la tasa de cambio en este momento".

### 4.6 Conversión de monedas: casos de prueba (Tablas 14 y 15)

- **API01 / API02** USD→EUR y EUR→USD (use la cuenta 5, que está en EUR): muestra la tasa.
- **API03** USD 100 → EUR: importe = 100 × tasa.
- **API04** Moneda no admitida (`XXX`): error controlado.
- **API05** API caída (cambie la URL por una inválida): mensaje de servicio no disponible.
- **API06** USD→USD: mismo importe.
- **INT01–INT04** Saldo de MySQL junto a la tasa de Frankfurter, el saldo convertido, la fecha de la tasa y el caso de API caída mostrando igual el saldo.

---

## 5. Integración final y presentación (los tres)

1. Cuando las ramas estén en `main`, cada uno prueba **todo el sistema** (no solo su módulo) contra **RDS**.
2. Repasen juntos los casos de prueba de las tres secciones con la BD recién reiniciada.
3. Despliegue final en Payara, y prueba del QR y del GPS desde un celular por HTTPS.
4. Cada integrante debe poder explicar su módulo y responder las 10 preguntas del enunciado. Repártanlas así:
   - Preguntas 3 y 4 (JPA e Hibernate): A.
   - Preguntas 5 y 9 (`BigDecimal` y POO): A.
   - Pregunta 6 (qué pasa si Frankfurter cae): C.
   - Preguntas 1, 2 y 7 (mashup, MVC y paquetes): todos.
   - Pregunta 8 (RDS): A.
   - Pregunta 10 (microservicios): B.
