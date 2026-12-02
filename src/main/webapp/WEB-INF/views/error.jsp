<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Error"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<section class="vacio" style="min-height:60dvh;align-content:center">
    <svg class="ico" aria-hidden="true"><use href="#i-escudo"/></svg>
    <c:choose>
        <c:when test="${pageContext.errorData.statusCode == 403}">
            <h1>Acceso denegado</h1>
            <p>No tienes permiso para ver esta página o este recurso.</p>
        </c:when>
        <c:when test="${pageContext.errorData.statusCode == 404}">
            <h1>No encontramos esa página</h1>
            <p>Puede que el enlace esté mal escrito o que este módulo todavía esté en desarrollo.</p>
        </c:when>
        <c:otherwise>
            <h1>Algo salió mal de nuestro lado</h1>
            <p>Intenta de nuevo en unos minutos. Si el problema sigue, avisa al administrador.</p>
        </c:otherwise>
    </c:choose>
    <a class="boton" href="${base}/dashboard">Volver al inicio</a>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
