<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Comercios y QR"/>
<c:set var="css" value="qr"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Comercios y códigos QR</h1>
        <p>Cada comercio recibe un código QR único. El QR guarda solo un identificador: nunca cuentas ni saldos.</p>
    </div>
</div>

<c:if test="${not empty error}">
    <p class="alerta error" role="alert"><c:out value="${error}"/></p>
</c:if>
<c:if test="${not empty param.creado}">
    <p class="alerta exito" role="status">Comercio registrado. Su código QR ya está generado.</p>
</c:if>

<section class="panel panel-sin-relleno" aria-labelledby="t-lista">
    <div class="panel-cab"><h2 id="t-lista">Comercios registrados</h2></div>
    <c:choose>
        <c:when test="${empty qrs}">
            <div class="vacio">
                <svg class="ico" aria-hidden="true"><use href="#i-tienda"/></svg>
                <strong>Aún no hay comercios</strong>
                <p>Registra el primero con el formulario de abajo y se generará su código QR.</p>
            </div>
        </c:when>
        <c:otherwise>
            <c:forEach var="qr" items="${qrs}">
                <article class="comercio-fila">
                    <c:url var="imagen" value="/admin/qr/imagen"><c:param name="id" value="${qr.idQR}"/></c:url>
                    <a href="${imagen}" target="_blank" rel="noopener" aria-label="Abrir el código QR de ${qr.establecimiento.nombre} en grande">
                        <img class="qr-imagen" src="${imagen}" width="128" height="128" alt="Código QR de ${qr.establecimiento.nombre}" loading="lazy">
                    </a>
                    <div>
                        <h3><c:out value="${qr.establecimiento.nombre}"/></h3>
                        <p class="ayuda">RUC <span class="num"><c:out value="${qr.establecimiento.ruc}"/></span> · Cuenta <span class="num"><c:out value="${qr.establecimiento.cuentaReceptora.numeroCuenta}"/></span></p>
                        <div class="comercio-meta">
                            <span class="estado ${qr.establecimiento.estado == 'ACTIVO' ? 'activo' : 'neutro'}">Comercio <c:out value="${fn:toLowerCase(qr.establecimiento.estado)}"/></span>
                            <span class="estado ${qr.estado == 'ACTIVO' ? 'activo' : 'neutro'}">QR <c:out value="${fn:toLowerCase(qr.estado)}"/></span>
                        </div>
                        <code class="qr-contenido" id="qr-${qr.idQR}">EUREKABANK|PAY|<c:out value="${qr.token}"/></code>
                        <div class="form-acciones form-acciones-tras">
                            <button type="button" class="boton secundario pequeno" data-copiar="qr-${qr.idQR}" aria-live="polite">Copiar contenido</button>
                            <a class="boton secundario pequeno" href="${imagen}" download="qr-${qr.establecimiento.ruc}.png">Descargar imagen</a>
                        </div>
                    </div>
                </article>
            </c:forEach>
        </c:otherwise>
    </c:choose>
</section>

<section class="panel separado" aria-labelledby="t-nuevo">
    <h2 id="t-nuevo">Registrar un comercio</h2>
    <c:choose>
        <c:when test="${empty cuentas}">
            <p class="alerta error alerta-tras-titulo">No hay cuentas comerciales libres para asignar. Crea una cuenta de tipo COMERCIAL primero.</p>
        </c:when>
        <c:otherwise>
            <form method="post" action="${base}/admin/establecimientos" class="form-grid form-tras-titulo">
                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                <label>Nombre del comercio
                    <input type="text" name="nombre" required maxlength="120" minlength="3">
                </label>
                <label>RUC (13 dígitos)
                    <input type="text" name="ruc" required maxlength="13" pattern="[0-9]{13}" inputmode="numeric">
                </label>
                <label class="ancho-completo">Cuenta receptora
                    <select name="cuentaReceptora" required>
                        <c:forEach var="cuenta" items="${cuentas}">
                            <option value="${cuenta.idCuenta}"><c:out value="${cuenta.numeroCuenta}"/> · <c:out value="${cuenta.moneda}"/></option>
                        </c:forEach>
                    </select>
                </label>
                <div class="ancho-completo form-acciones"><button type="submit" class="boton">Registrar y generar QR</button></div>
            </form>
        </c:otherwise>
    </c:choose>
</section>

<script>
    // Copiar el contenido del QR sirve para probar el pago sin cámara.
    document.querySelectorAll("[data-copiar]").forEach(function (boton) {
        boton.addEventListener("click", function () {
            var texto = document.getElementById(boton.dataset.copiar).textContent;
            var original = boton.textContent;
            var listo = function () { boton.textContent = "Copiado"; setTimeout(function () { boton.textContent = original; }, 1600); };
            if (navigator.clipboard) { navigator.clipboard.writeText(texto).then(listo); }
            else { var r = document.createRange(); r.selectNodeContents(document.getElementById(boton.dataset.copiar));
                   var s = getSelection(); s.removeAllRanges(); s.addRange(r); }
        });
    });
</script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
