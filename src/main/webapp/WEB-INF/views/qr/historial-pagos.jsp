<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Mis pagos"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/qr.css">

<section class="tarjeta qr-pagina">
    <h1>Mis pagos con QR</h1>
    <c:choose>
        <c:when test="${empty pagos}">
            <p>Todavía no tiene pagos registrados.</p>
        </c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table>
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Comercio</th>
                            <th>Referencia</th>
                            <th class="monto">Importe</th>
                            <th>Estado</th>
                            <th>Comprobante</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="pago" items="${pagos}">
                            <tr>
                                <td><c:out value="${pago.fecha}"/></td>
                                <td><c:out value="${pago.comercio}"/></td>
                                <td><c:out value="${pago.referencia}"/></td>
                                <td class="monto"><c:out value="${pago.moneda}"/> <c:out value="${pago.importe}"/></td>
                                <td><c:out value="${pago.estado}"/></td>
                                <td>
                                    <c:url var="enlace" value="/pago/comprobante">
                                        <c:param name="ref" value="${pago.referencia}"/>
                                    </c:url>
                                    <a href="${enlace}">Ver</a>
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
