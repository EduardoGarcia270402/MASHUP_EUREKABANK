<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Pagos QR"/>
<c:set var="css" value="qr"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Pagos con QR</h1>
        <p>Anular un pago devuelve el importe al cliente y lo descuenta de la cuenta del comercio. Queda registrado en ambos historiales.</p>
    </div>
</div>

<c:if test="${not empty mensaje}">
    <p class="alerta ${resultado == 'ok' ? 'exito' : 'error'}" role="${resultado == 'ok' ? 'status' : 'alert'}"><c:out value="${mensaje}"/></p>
</c:if>

<section class="panel panel-sin-relleno">
    <c:choose>
        <c:when test="${empty pagos}">
            <div class="vacio">
                <svg class="ico" aria-hidden="true"><use href="#i-recibo"/></svg>
                <strong>Todavía no hay pagos</strong>
                <p>Los pagos de los clientes aparecerán aquí en cuanto se hagan.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="tabla-apilada">
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Referencia</th>
                            <th>Cliente</th>
                            <th>Comercio</th>
                            <th class="monto">Importe</th>
                            <th>Estado</th>
                            <th><span class="sr-only">Acción</span></th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="pago" items="${pagos}">
                            <tr>
                                <td data-label="Fecha" class="num"><c:out value="${pago.fecha}"/></td>
                                <td data-label="Referencia" class="num"><c:out value="${pago.referencia}"/></td>
                                <td data-label="Cliente"><c:out value="${pago.cliente}"/></td>
                                <td data-label="Comercio"><c:out value="${pago.comercio}"/></td>
                                <td data-label="Importe" class="monto"><c:out value="${pago.importe}"/></td>
                                <td data-label="Estado"><span class="estado ${pago.estado == 'COMPLETADO' ? 'activo' : 'neutro'}"><c:out value="${pago.estado == 'COMPLETADO' ? 'Completado' : (pago.estado == 'ANULADO' ? 'Anulado' : pago.estado)}"/></span></td>
                                <td class="sin-etiqueta">
                                    <c:if test="${pago.anulable}">
                                        <form method="post" action="${base}/admin/pagos"
                                              onsubmit="return confirm('¿Anular este pago? El importe se devolverá al cliente.');">
                                            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                            <input type="hidden" name="referencia" value="<c:out value='${pago.referencia}'/>">
                                            <button type="submit" class="boton secundario pequeno">Anular<span class="sr-only"> el pago <c:out value="${pago.referencia}"/></span></button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
