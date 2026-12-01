<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Pagar con QR"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/qr.css">

<section class="tarjeta qr-pagina">
    <h1>Pagar con QR</h1>
    <c:if test="${not empty error}">
        <p class="alerta error" role="alert"><c:out value="${error}"/></p>
    </c:if>
    <p>Escanee el código QR del comercio o escriba su contenido.</p>

    <div id="lector-qr" class="lector"></div>
    <p id="estado-camara" class="ayuda" aria-live="polite"></p>
    <button type="button" id="iniciar-camara" class="boton secundario">Usar la cámara</button>

    <form method="post" action="${pageContext.request.contextPath}/pago/qr" class="formulario" id="formulario-qr">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <label>Contenido del código
            <input type="text" id="contenidoQR" name="contenidoQR" maxlength="120" required autocomplete="off"
                   placeholder="EUREKABANK|PAY|...">
        </label>
        <button type="submit" class="boton">Continuar</button>
    </form>
</section>

<script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
<script src="${pageContext.request.contextPath}/js/qr.js"></script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
