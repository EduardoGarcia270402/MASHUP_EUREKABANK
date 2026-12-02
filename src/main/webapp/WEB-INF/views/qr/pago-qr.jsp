<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Pagar con QR"/>
<c:set var="css" value="qr"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Pagar con QR</h1>
        <p>Escanea el código del comercio. Verás su nombre antes de confirmar cualquier pago.</p>
    </div>
    <a class="boton secundario" href="${base}/pagos/historial"><svg class="ico" aria-hidden="true"><use href="#i-recibo"/></svg>Mis pagos</a>
</div>

<c:if test="${not empty error}">
    <p class="alerta error" role="alert"><c:out value="${error}"/></p>
</c:if>

<div class="escaneo">
    <section class="panel" aria-labelledby="t-camara">
        <h2 id="t-camara" class="sr-only">Escanear con la cámara</h2>
        <div class="visor" id="visor">
            <div id="lector-qr" class="lector"></div>
            <div class="visor-reposo">
                <svg class="ico" aria-hidden="true"><use href="#i-camara"/></svg>
                <span>La cámara está apagada</span>
            </div>
            <div class="marco" aria-hidden="true"><i></i><i></i><i></i><i></i></div>
        </div>
        <div class="visor-acciones">
            <p id="estado-camara" class="ayuda" aria-live="polite"></p>
            <button type="button" id="iniciar-camara" class="boton ancho">
                <svg class="ico" aria-hidden="true"><use href="#i-camara"/></svg>Activar la cámara
            </button>
        </div>
    </section>

    <section class="panel" aria-labelledby="t-manual">
        <h2 id="t-manual">¿Prefieres escribir el código?</h2>
        <p class="ayuda ayuda-form">Pega el contenido del QR del comercio. Empieza con <code>EUREKABANK|PAY|</code>.</p>
        <form method="post" action="${base}/pago/qr" class="formulario" id="formulario-qr">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <label>Contenido del código
                <input type="text" id="contenidoQR" name="contenidoQR" maxlength="120" required autocomplete="off"
                       autocapitalize="none" spellcheck="false" placeholder="EUREKABANK|PAY|…">
            </label>
            <button type="submit" class="boton">Revisar pago</button>
        </form>
    </section>
</div>

<script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
<script src="${base}/js/qr.js?v=3"></script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
