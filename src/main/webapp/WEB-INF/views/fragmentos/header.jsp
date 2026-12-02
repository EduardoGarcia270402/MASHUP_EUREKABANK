<%-- Cabecera común. Uso en cada vista:
     <c:set var="titulo" value="Mis cuentas"/>
     <c:set var="css" value="banca"/>        (opcional: css/banca.css en el <head>)
     <%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
     ... contenido ...
     <%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
--%>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="en_US" scope="request"/>
<c:set var="base" value="${pageContext.request.contextPath}"/>
<c:set var="ruta" value="${requestScope['jakarta.servlet.forward.request_uri']}"/>
<c:set var="conSesion" value="${not empty sessionScope.idCliente}"/>
<c:set var="activoInicio" value="${fn:startsWith(ruta, base.concat('/dashboard'))}"/>
<c:set var="activoCuentas" value="${fn:startsWith(ruta, base.concat('/cuentas')) or fn:startsWith(ruta, base.concat('/movimientos'))}"/>
<c:set var="activoConversion" value="${fn:startsWith(ruta, base.concat('/conversion'))}"/>
<c:set var="activoPagos" value="${fn:startsWith(ruta, base.concat('/pago'))}"/>
<c:set var="activoAgencias" value="${fn:startsWith(ruta, base.concat('/agencias'))}"/>
<c:set var="activoAdmComercios" value="${fn:startsWith(ruta, base.concat('/admin/establecimientos'))}"/>
<c:set var="activoAdmPagos" value="${fn:startsWith(ruta, base.concat('/admin/pagos'))}"/>
<c:set var="activoAdmAgencias" value="${fn:startsWith(ruta, base.concat('/admin/agencias'))}"/>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <meta name="color-scheme" content="light dark">
    <meta name="theme-color" content="#0e3732">
    <title><c:out value="${titulo}"/> · EurekaBank</title>
    <link rel="stylesheet" href="${base}/css/estilos.css?v=3">
    <c:if test="${not empty css}"><link rel="stylesheet" href="${base}/css/${css}.css?v=3"></c:if>
</head>
<body class="${conSesion ? 'con-sesion' : 'invitado'}">

<%-- Iconos: una sola familia, trazo de 1.75 sobre rejilla de 24 --%>
<svg width="0" height="0" style="position:absolute" aria-hidden="true" focusable="false">
    <symbol id="i-inicio" viewBox="0 0 24 24"><path d="M3 11.5 12 4l9 7.5"/><path d="M5.5 10v9.5h13V10"/><path d="M10 19.5v-5h4v5"/></symbol>
    <symbol id="i-cuentas" viewBox="0 0 24 24"><rect x="3" y="6" width="18" height="13" rx="2.5"/><path d="M3 10.5h18"/><path d="M16.5 15h1.5"/></symbol>
    <symbol id="i-cambio" viewBox="0 0 24 24"><path d="M4 8h14"/><path d="m14.5 4.5 3.5 3.5-3.5 3.5"/><path d="M20 16H6"/><path d="m9.5 12.5-3.5 3.5 3.5 3.5"/></symbol>
    <symbol id="i-qr" viewBox="0 0 24 24"><rect x="4" y="4" width="6" height="6" rx="1"/><rect x="14" y="4" width="6" height="6" rx="1"/><rect x="4" y="14" width="6" height="6" rx="1"/><path d="M14 14h3v3h-3zM20 14v.01M17 20h3v-3M14 20v.01"/></symbol>
    <symbol id="i-pin" viewBox="0 0 24 24"><path d="M12 21s-6.5-5.6-6.5-11a6.5 6.5 0 0 1 13 0c0 5.4-6.5 11-6.5 11Z"/><circle cx="12" cy="10" r="2.4"/></symbol>
    <symbol id="i-recibo" viewBox="0 0 24 24"><path d="M6 3.5h12v17l-3-2-3 2-3-2-3 2Z"/><path d="M9 8.5h6M9 12h6"/></symbol>
    <symbol id="i-tienda" viewBox="0 0 24 24"><path d="M4 9.5 5.5 4h13L20 9.5"/><path d="M4 9.5a2.7 2.7 0 0 0 5.3 0 2.7 2.7 0 0 0 5.4 0 2.7 2.7 0 0 0 5.3 0"/><path d="M5.5 12.5V20h13v-7.5"/></symbol>
    <symbol id="i-salir" viewBox="0 0 24 24"><path d="M9 4H5.5A1.5 1.5 0 0 0 4 5.5v13A1.5 1.5 0 0 0 5.5 20H9"/><path d="m15 8 4 4-4 4"/><path d="M19 12H9"/></symbol>
    <symbol id="i-check" viewBox="0 0 24 24"><path d="m5 12.5 4.5 4.5L19 7.5"/></symbol>
    <symbol id="i-der" viewBox="0 0 24 24"><path d="m9.5 6 6 6-6 6"/></symbol>
    <symbol id="i-izq" viewBox="0 0 24 24"><path d="M19 12H5"/><path d="m11 6-6 6 6 6"/></symbol>
    <symbol id="i-camara" viewBox="0 0 24 24"><path d="M4 8.5A1.5 1.5 0 0 1 5.5 7H8l1.2-2h5.6L16 7h2.5A1.5 1.5 0 0 1 20 8.5v9a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 17.5Z"/><circle cx="12" cy="13" r="3.2"/></symbol>
    <symbol id="i-escudo" viewBox="0 0 24 24"><path d="M12 3.5 5 6v5.5c0 4.2 2.8 7.4 7 9 4.2-1.6 7-4.8 7-9V6Z"/><path d="m9 12 2.2 2.2 4-4.2"/></symbol>
    <symbol id="i-imprimir" viewBox="0 0 24 24"><path d="M7 9V4h10v5"/><rect x="4" y="9" width="16" height="8" rx="2"/><path d="M7 14h10v6H7z"/></symbol>
    <symbol id="i-mas" viewBox="0 0 24 24"><path d="M12 5v14M5 12h14"/></symbol>
    <symbol id="i-objetivo" viewBox="0 0 24 24"><circle cx="12" cy="12" r="6.5"/><path d="M12 3v3.5M12 17.5V21M3 12h3.5M17.5 12H21"/></symbol>
    <symbol id="i-lupa" viewBox="0 0 24 24"><circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/></symbol>
</svg>

<c:choose>
<c:when test="${conSesion}">
<a class="saltar" href="#contenido">Saltar al contenido</a>
<div class="app">
    <header class="barra-movil">
        <a class="marca" href="${base}/dashboard">
            <svg viewBox="0 0 32 32" aria-hidden="true"><rect width="32" height="32" rx="9" fill="#0b7a68"/><path d="M9.5 10.5h13M9.5 16h9M9.5 21.5h13" stroke="#fff" stroke-width="2.6" stroke-linecap="round" fill="none"/></svg>
            EurekaBank
        </a>
        <form class="salir" method="post" action="${base}/logout">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <button type="submit" aria-label="Cerrar sesión"><svg class="ico" aria-hidden="true"><use href="#i-salir"/></svg></button>
        </form>
    </header>

    <aside class="riel">
        <a class="marca" href="${base}/dashboard">
            <svg viewBox="0 0 32 32" aria-hidden="true"><rect width="32" height="32" rx="9" fill="#0b7a68"/><path d="M9.5 10.5h13M9.5 16h9M9.5 21.5h13" stroke="#fff" stroke-width="2.6" stroke-linecap="round" fill="none"/></svg>
            EurekaBank
        </a>

        <nav class="menu" aria-label="Principal">
            <a href="${base}/dashboard" <c:if test="${activoInicio}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-inicio"/></svg>Inicio</a>
            <a href="${base}/cuentas" <c:if test="${activoCuentas}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-cuentas"/></svg>Cuentas</a>
            <a href="${base}/pago/qr" <c:if test="${activoPagos}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-qr"/></svg><span>Pagar<span class="mas"> con QR</span></span></a>
            <a href="${base}/conversion" <c:if test="${activoConversion}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-cambio"/></svg>Convertir</a>
            <a href="${base}/agencias" <c:if test="${activoAgencias}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-pin"/></svg>Agencias</a>

            <c:if test="${sessionScope.rol == 'ADMIN'}">
                <p class="menu-grupo">Administración</p>
                <a class="solo-escritorio" href="${base}/admin/establecimientos" <c:if test="${activoAdmComercios}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-tienda"/></svg>Comercios</a>
                <a class="solo-escritorio" href="${base}/admin/pagos" <c:if test="${activoAdmPagos}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-recibo"/></svg>Pagos QR</a>
                <a class="solo-escritorio" href="${base}/admin/agencias" <c:if test="${activoAdmAgencias}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-escudo"/></svg>Editar agencias</a>
                <%-- En celular las tres pantallas de administración se reúnen en una pestaña y un submenú --%>
                <a class="solo-movil" href="${base}/admin/establecimientos" <c:if test="${activoAdmComercios or activoAdmPagos or activoAdmAgencias}">aria-current="page"</c:if>><svg class="ico" aria-hidden="true"><use href="#i-escudo"/></svg>Admin</a>
            </c:if>
        </nav>

        <div class="usuario">
            <span class="avatar" aria-hidden="true"><c:out value="${fn:toUpperCase(fn:substring(sessionScope.nombreCliente, 0, 1))}"/></span>
            <div class="usuario-datos">
                <strong><c:out value="${sessionScope.nombreCliente}"/></strong>
                <span><c:out value="${sessionScope.rol == 'ADMIN' ? 'Administrador' : 'Cliente'}"/></span>
            </div>
            <form class="salir" method="post" action="${base}/logout">
                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                <button type="submit" aria-label="Cerrar sesión" title="Cerrar sesión"><svg class="ico" aria-hidden="true"><use href="#i-salir"/></svg></button>
            </form>
        </div>
    </aside>

    <div class="contenido-app">
        <main class="contenido" id="contenido">
            <c:if test="${sessionScope.rol == 'ADMIN' and fn:startsWith(ruta, base.concat('/admin'))}">
                <nav class="subnav" aria-label="Administración">
                    <a href="${base}/admin/establecimientos" <c:if test="${activoAdmComercios}">aria-current="page"</c:if>>Comercios</a>
                    <a href="${base}/admin/pagos" <c:if test="${activoAdmPagos}">aria-current="page"</c:if>>Pagos QR</a>
                    <a href="${base}/admin/agencias" <c:if test="${activoAdmAgencias}">aria-current="page"</c:if>>Agencias</a>
                </nav>
            </c:if>
</c:when>
<c:otherwise>
    <main class="contenido-invitado" id="contenido">
</c:otherwise>
</c:choose>
