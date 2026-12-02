<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Inicio"/>
<c:set var="css" value="banca"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Hola, <c:out value="${fn:substringBefore(sessionScope.nombreCliente, ' ')}"/></h1>
        <p>Tus cuentas de un vistazo.</p>
    </div>
    <a class="boton" href="${base}/pago/qr"><svg class="ico" aria-hidden="true"><use href="#i-qr"/></svg>Pagar con QR</a>
</div>

<c:if test="${not empty errorResumen}">
    <p class="alerta error" role="alert"><c:out value="${errorResumen}"/></p>
</c:if>

<c:if test="${not empty totales}">
    <section class="totales escalonado" aria-labelledby="t-total">
        <h2 id="t-total" class="totales-titulo">Saldo total</h2>
        <c:forEach var="total" items="${totales}" varStatus="s">
            <div class="total" style="--i:${s.index}">
                <span class="total-moneda"><c:out value="${total.key}"/></span>
                <strong class="total-valor monto"><fmt:formatNumber value="${total.value}" minFractionDigits="2" maxFractionDigits="2"/></strong>
            </div>
        </c:forEach>
    </section>
</c:if>

<div class="rejilla">
    <section class="panel panel-sin-relleno" aria-labelledby="t-cuentas">
        <div class="panel-cab">
            <h2 id="t-cuentas">Cuentas</h2>
            <a class="enlace" href="${base}/cuentas">Ver todas</a>
        </div>
        <c:choose>
            <c:when test="${empty cuentas}">
                <div class="vacio">
                    <svg class="ico" aria-hidden="true"><use href="#i-cuentas"/></svg>
                    <strong>Todavía no tienes cuentas</strong>
                    <p>Cuando el banco abra una a tu nombre, la verás aquí con su saldo.</p>
                </div>
            </c:when>
            <c:otherwise>
                <ul class="filas escalonado">
                    <c:forEach var="cuenta" items="${cuentas}" varStatus="s">
                        <li style="--i:${s.index}">
                            <a class="fila" href="${base}/movimientos?idCuenta=${cuenta.idCuenta}">
                                <span class="fila-icono"><svg class="ico" aria-hidden="true"><use href="#i-cuentas"/></svg></span>
                                <span class="fila-texto">
                                    <strong><c:out value="${cuenta.tipo}"/></strong>
                                    <span class="num"><c:out value="${cuenta.numeroCuenta}"/></span>
                                </span>
                                <span class="fila-valor">
                                    <strong class="monto"><fmt:formatNumber value="${cuenta.saldo}" minFractionDigits="2" maxFractionDigits="2"/> <small><c:out value="${cuenta.moneda}"/></small></strong>
                                    <span class="estado ${cuenta.estado == 'ACTIVA' ? 'activo' : 'inactivo'}"><c:out value="${cuenta.estado == 'ACTIVA' ? 'Activa' : 'Inactiva'}"/></span>
                                </span>
                                <svg class="ico fila-flecha" aria-hidden="true"><use href="#i-der"/></svg>
                            </a>
                        </li>
                    </c:forEach>
                </ul>
            </c:otherwise>
        </c:choose>
    </section>

    <aside class="panel panel-sin-relleno" aria-labelledby="t-atajos">
        <div class="panel-cab"><h2 id="t-atajos">Qué quieres hacer</h2></div>
        <ul class="filas">
            <li><a class="fila fila-simple" href="${base}/conversion">
                <span class="fila-icono"><svg class="ico" aria-hidden="true"><use href="#i-cambio"/></svg></span>
                <span class="fila-texto"><strong>Convertir un saldo</strong><span>Con la tasa de referencia del día</span></span>
                <svg class="ico fila-flecha" aria-hidden="true"><use href="#i-der"/></svg></a></li>
            <li><a class="fila fila-simple" href="${base}/pagos/historial">
                <span class="fila-icono"><svg class="ico" aria-hidden="true"><use href="#i-recibo"/></svg></span>
                <span class="fila-texto"><strong>Mis pagos con QR</strong><span>Historial y comprobantes</span></span>
                <svg class="ico fila-flecha" aria-hidden="true"><use href="#i-der"/></svg></a></li>
            <li><a class="fila fila-simple" href="${base}/agencias">
                <span class="fila-icono"><svg class="ico" aria-hidden="true"><use href="#i-pin"/></svg></span>
                <span class="fila-texto"><strong>Buscar una agencia</strong><span>Rutas desde tu ubicación</span></span>
                <svg class="ico fila-flecha" aria-hidden="true"><use href="#i-der"/></svg></a></li>
        </ul>
    </aside>
</div>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
