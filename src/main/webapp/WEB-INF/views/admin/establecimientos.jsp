<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Comercios y QR"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/qr.css">

<h1>Comercios y códigos QR</h1>

<c:if test="${not empty error}">
    <p class="alerta error" role="alert"><c:out value="${error}"/></p>
</c:if>
<c:if test="${not empty param.creado}">
    <p class="alerta exito">Comercio registrado. Su código QR fue generado.</p>
</c:if>

<section class="tarjeta qr-pagina">
    <h2>Registrar comercio</h2>
    <c:choose>
        <c:when test="${empty cuentas}">
            <p class="alerta error">No hay cuentas comerciales disponibles para asignar.</p>
        </c:when>
        <c:otherwise>
            <form method="post" action="${pageContext.request.contextPath}/admin/establecimientos" class="formulario">
                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                <label>Nombre del comercio
                    <input type="text" name="nombre" required maxlength="120" minlength="3">
                </label>
                <label>RUC (13 dígitos)
                    <input type="text" name="ruc" required maxlength="13" pattern="[0-9]{13}" inputmode="numeric">
                </label>
                <label>Cuenta receptora
                    <select name="cuentaReceptora" required>
                        <c:forEach var="cuenta" items="${cuentas}">
                            <option value="${cuenta.idCuenta}">
                                <c:out value="${cuenta.numeroCuenta}"/> &middot; <c:out value="${cuenta.moneda}"/>
                            </option>
                        </c:forEach>
                    </select>
                </label>
                <button type="submit" class="boton">Registrar y generar QR</button>
            </form>
        </c:otherwise>
    </c:choose>
</section>

<section class="tarjeta qr-pagina">
    <h2>Comercios registrados</h2>
    <c:choose>
        <c:when test="${empty qrs}">
            <p>No hay comercios registrados.</p>
        </c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table>
                    <thead>
                        <tr>
                            <th>Comercio</th>
                            <th>RUC</th>
                            <th>Cuenta receptora</th>
                            <th>Estado</th>
                            <th>Código QR</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="qr" items="${qrs}">
                            <tr>
                                <td><c:out value="${qr.establecimiento.nombre}"/></td>
                                <td><c:out value="${qr.establecimiento.ruc}"/></td>
                                <td><c:out value="${qr.establecimiento.cuentaReceptora.numeroCuenta}"/></td>
                                <td><c:out value="${qr.establecimiento.estado}"/> / <c:out value="${qr.estado}"/></td>
                                <td>
                                    <c:url var="imagen" value="/admin/qr/imagen">
                                        <c:param name="id" value="${qr.idQR}"/>
                                    </c:url>
                                    <img class="qr-imagen" src="${imagen}" width="160" height="160"
                                         alt="Código QR de ${qr.establecimiento.nombre}">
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
