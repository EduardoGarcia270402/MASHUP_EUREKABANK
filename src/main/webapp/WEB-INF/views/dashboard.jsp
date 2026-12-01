<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Panel"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<h1>Hola, <c:out value="${sessionScope.nombreCliente}"/></h1>

<%-- Integrante A: aquí va el resumen de cuentas y saldos (atributo "cuentas"). --%>

<section class="modulos">
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/cuentas">
        <h2>Cuentas y movimientos</h2>
        <p>Saldos, depósitos, retiros e historial.</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/conversion">
        <h2>Conversión de moneda</h2>
        <p>Tu saldo en otras monedas (Frankfurter).</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/pago/qr">
        <h2>Pagar con QR</h2>
        <p>Escanea el código del comercio y paga.</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/pagos/historial">
        <h2>Mis pagos QR</h2>
        <p>Historial y comprobantes.</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/agencias">
        <h2>Agencias y rutas</h2>
        <p>Encuentra la agencia más cercana y la mejor ruta.</p>
    </a>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
