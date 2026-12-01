<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Pagos QR"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/qr.css">

<section class="tarjeta qr-pagina">
    <h1>Pagos QR</h1>
    <p>Un pago completado se puede anular: el importe vuelve a la cuenta del cliente y sale de la cuenta del comercio.</p>

    <c:if test="${not empty mensaje}">
        <p class="alerta ${resultado == 'ok' ? 'exito' : 'error'}"><c:out value="${mensaje}"/></p>
    </c:if>

    <c:choose>
        <c:when test="${empty pagos}">
            <p>Todavía no hay pagos registrados.</p>
        </c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table>
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Referencia</th>
                            <th>Cliente</th>
                            <th>Comercio</th>
                            <th class="monto">Importe</th>
                            <th>Estado</th>
                            <th></th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="pago" items="${pagos}">
                            <tr>
                                <td><c:out value="${pago.fecha}"/></td>
                                <td><c:out value="${pago.referencia}"/></td>
                                <td><c:out value="${pago.cliente}"/></td>
                                <td><c:out value="${pago.comercio}"/></td>
                                <td class="monto"><c:out value="${pago.importe}"/></td>
                                <td><c:out value="${pago.estado}"/></td>
                                <td>
                                    <c:if test="${pago.anulable}">
                                        <form method="post" action="${pageContext.request.contextPath}/admin/pagos"
                                              onsubmit="return confirm('¿Anular este pago? El importe se devolverá al cliente.');">
                                            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                            <input type="hidden" name="referencia" value="<c:out value='${pago.referencia}'/>">
                                            <button type="submit" class="boton">Anular</button>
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
