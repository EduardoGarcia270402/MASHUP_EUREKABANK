<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Mis pagos"/>
<c:set var="css" value="qr"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Mis pagos con QR</h1>
        <p>Cada pago tiene un comprobante que puedes consultar o imprimir.</p>
    </div>
    <a class="boton" href="${base}/pago/qr"><svg class="ico" aria-hidden="true"><use href="#i-qr"/></svg>Nuevo pago</a>
</div>

<section class="panel panel-sin-relleno">
    <c:choose>
        <c:when test="${empty pagos}">
            <div class="vacio">
                <svg class="ico" aria-hidden="true"><use href="#i-recibo"/></svg>
                <strong>Todavía no has hecho pagos</strong>
                <p>Cuando pagues a un comercio con su código QR, el comprobante aparecerá aquí.</p>
                <a class="boton" href="${base}/pago/qr">Pagar con QR</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="tabla-apilada">
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Comercio</th>
                            <th>Referencia</th>
                            <th class="monto">Importe</th>
                            <th>Estado</th>
                            <th><span class="sr-only">Comprobante</span></th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="pago" items="${pagos}">
                            <tr>
                                <td data-label="Fecha" class="num"><c:out value="${pago.fecha}"/></td>
                                <td data-label="Comercio"><c:out value="${pago.comercio}"/></td>
                                <td data-label="Referencia" class="num"><c:out value="${pago.referencia}"/></td>
                                <td data-label="Importe" class="monto"><c:out value="${pago.importe}"/> <c:out value="${pago.moneda}"/></td>
                                <td data-label="Estado">
                                    <span class="estado ${pago.estado == 'COMPLETADO' ? 'activo' : 'neutro'}">
                                        <c:out value="${pago.estado == 'COMPLETADO' ? 'Completado' : (pago.estado == 'ANULADO' ? 'Anulado' : pago.estado)}"/>
                                    </span>
                                </td>
                                <td class="sin-etiqueta">
                                    <c:url var="enlace" value="/pago/comprobante">
                                        <c:param name="ref" value="${pago.referencia}"/>
                                    </c:url>
                                    <a class="boton secundario pequeno" href="${enlace}">Comprobante<span class="sr-only"> del pago <c:out value="${pago.referencia}"/></span></a>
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
