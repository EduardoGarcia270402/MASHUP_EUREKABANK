<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Error"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<section class="tarjeta angosta">
    <c:choose>
        <c:when test="${pageContext.errorData.statusCode == 403}"><h1>Acceso denegado</h1></c:when>
        <c:when test="${pageContext.errorData.statusCode == 404}"><h1>Página no encontrada</h1><p>Este módulo puede estar todavía en desarrollo.</p></c:when>
        <c:otherwise><h1>Ocurrió un error</h1><p>Intente nuevamente más tarde.</p></c:otherwise>
    </c:choose>
    <a class="boton" href="${pageContext.request.contextPath}/dashboard">Volver al inicio</a>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
