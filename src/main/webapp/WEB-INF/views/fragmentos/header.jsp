<%-- Cabecera común. Uso en cada vista:
     <c:set var="titulo" value="Mis cuentas"/>
     <%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
     ... contenido ...
     <%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
--%>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>EurekaBank - <c:out value="${titulo}"/></title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
<header class="barra">
    <a class="marca" href="${pageContext.request.contextPath}/dashboard">EurekaBank</a>
    <c:if test="${not empty sessionScope.idCliente}">
        <nav class="menu">
            <a href="${pageContext.request.contextPath}/cuentas">Cuentas</a>
            <a href="${pageContext.request.contextPath}/conversion">Conversión</a>
            <a href="${pageContext.request.contextPath}/pago/qr">Pagar con QR</a>
            <a href="${pageContext.request.contextPath}/pagos/historial">Mis pagos</a>
            <a href="${pageContext.request.contextPath}/agencias">Agencias</a>
            <c:if test="${sessionScope.rol == 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/admin/establecimientos">Comercios</a>
                <a href="${pageContext.request.contextPath}/admin/pagos">Pagos QR</a>
                <a href="${pageContext.request.contextPath}/admin/agencias">Admin agencias</a>
            </c:if>
        </nav>
        <form class="salir" method="post" action="${pageContext.request.contextPath}/logout">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <span><c:out value="${sessionScope.nombreCliente}"/></span>
            <button type="submit">Salir</button>
        </form>
    </c:if>
</header>
<main class="contenido">
