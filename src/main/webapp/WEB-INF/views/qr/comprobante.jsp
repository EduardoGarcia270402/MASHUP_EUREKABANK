<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Comprobante de pago"/>
<c:set var="css" value="qr"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="comprobante-envoltura">
    <article class="ticket" aria-labelledby="t-comp">
        <c:choose>
            <c:when test="${pago.estado == 'COMPLETADO'}">
                <div class="sello" aria-hidden="true"><svg viewBox="0 0 24 24"><path class="trazo" d="m5.5 12.5 4.2 4.2L18.5 8"/></svg></div>
                <h1 id="t-comp">Pago completado</h1>
            </c:when>
            <c:otherwise>
                <div class="sello anulado" aria-hidden="true"><svg viewBox="0 0 24 24"><path d="M6 12h12"/></svg></div>
                <h1 id="t-comp">Pago <c:out value="${fn:toLowerCase(pago.estado)}"/></h1>
            </c:otherwise>
        </c:choose>

        <span class="cifra monto"><c:out value="${pago.importe}"/> <small><c:out value="${pago.moneda}"/></small></span>

        <dl class="lider">
            <div><dt>Comercio</dt><dd><c:out value="${comercio}"/></dd></div>
            <div><dt>Desde la cuenta</dt><dd class="num"><c:out value="${cuentaEnmascarada}"/></dd></div>
            <div><dt>Fecha</dt><dd class="num"><c:out value="${fecha}"/></dd></div>
            <div><dt>Referencia</dt><dd class="num"><c:out value="${pago.referencia}"/></dd></div>
        </dl>
    </article>

    <div class="comprobante-acciones no-imprimir">
        <button type="button" class="boton secundario" onclick="window.print()"><svg class="ico" aria-hidden="true"><use href="#i-imprimir"/></svg>Imprimir</button>
        <a class="boton" href="${base}/pagos/historial">Ver mis pagos</a>
    </div>
</div>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
