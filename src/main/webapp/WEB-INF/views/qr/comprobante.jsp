<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Comprobante de pago"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/qr.css">

<section class="tarjeta qr-pagina">
    <h1>Comprobante de pago</h1>
    <dl class="comprobante">
        <dt>Referencia</dt>
        <dd><c:out value="${pago.referencia}"/></dd>
        <dt>Fecha</dt>
        <dd><c:out value="${fecha}"/></dd>
        <dt>Comercio</dt>
        <dd><c:out value="${comercio}"/></dd>
        <dt>Cuenta de origen</dt>
        <dd><c:out value="${cuentaEnmascarada}"/></dd>
        <dt>Importe</dt>
        <dd class="monto"><c:out value="${pago.moneda}"/> <c:out value="${pago.importe}"/></dd>
        <dt>Estado</dt>
        <dd><c:out value="${pago.estado}"/></dd>
    </dl>
    <a class="boton" href="${pageContext.request.contextPath}/pagos/historial">Mis pagos</a>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
