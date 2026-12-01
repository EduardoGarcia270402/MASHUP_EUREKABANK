<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Ingreso"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<section class="tarjeta angosta">
    <h1>Ingreso a EurekaBank</h1>
    <c:if test="${not empty error}">
        <p class="alerta error"><c:out value="${error}"/></p>
    </c:if>
    <form method="post" action="${pageContext.request.contextPath}/login" class="formulario">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <label>Usuario
            <input type="text" name="username" required autocomplete="username" maxlength="50">
        </label>
        <label>Contraseña
            <input type="password" name="password" required autocomplete="current-password">
        </label>
        <button type="submit" class="boton">Ingresar</button>
    </form>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
