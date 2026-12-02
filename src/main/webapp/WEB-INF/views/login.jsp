<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Ingreso"/>
<c:set var="css" value="acceso"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="acceso">
    <section class="acceso-marca">
        <a class="marca" href="${base}/login">
            <svg viewBox="0 0 32 32" aria-hidden="true"><rect width="32" height="32" rx="9" fill="#0b7a68"/><path d="M9.5 10.5h13M9.5 16h9M9.5 21.5h13" stroke="#fff" stroke-width="2.6" stroke-linecap="round" fill="none"/></svg>
            EurekaBank
        </a>
        <div class="acceso-mensaje">
            <h1>Consulta tus saldos y paga con QR.</h1>
            <p>Revisa tus cuentas, paga a un comercio escaneando su código y encuentra la agencia más cercana.</p>
        </div>
        <p class="acceso-pie">Prototipo académico. No procesa dinero real.</p>
    </section>

    <section class="acceso-formulario">
        <div class="acceso-caja">
            <h2>Ingresa a tu cuenta</h2>

            <c:if test="${not empty error}">
                <p class="alerta error" role="alert"><c:out value="${error}"/></p>
            </c:if>

            <form method="post" action="${base}/login" class="formulario" id="form-acceso">
                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                <label>Usuario
                    <input type="text" name="username" required autocomplete="username" maxlength="50"
                           autocapitalize="none" spellcheck="false" autofocus>
                </label>
                <label>Contraseña
                    <input type="password" name="password" required autocomplete="current-password">
                </label>
                <button type="submit" class="boton ancho">Ingresar</button>
            </form>

            <details class="usuarios-prueba">
                <summary>Usuarios de prueba</summary>
                <dl class="lider">
                    <div><dt>jperez</dt><dd>Cliente</dd></div>
                    <div><dt>mlopez</dt><dd>Cliente</dd></div>
                    <div><dt>admin</dt><dd>Administrador</dd></div>
                </dl>
                <p class="nota">Contraseña de los tres: <code>Eureka2026*</code>. Datos ficticios del prototipo.</p>
            </details>
        </div>
    </section>
</div>

<script>
    // Evita el doble envío y deja claro que se está procesando.
    document.getElementById("form-acceso").addEventListener("submit", function (e) {
        var b = this.querySelector("button[type=submit]");
        if (b.getAttribute("aria-busy") === "true") { e.preventDefault(); return; }
        b.setAttribute("aria-busy", "true");
    });
</script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
