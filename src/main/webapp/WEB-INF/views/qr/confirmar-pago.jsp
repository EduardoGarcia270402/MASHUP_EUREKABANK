<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Confirmar pago"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/qr.css">

<section class="tarjeta qr-pagina">
    <h1>Confirmar pago</h1>
    <c:if test="${not empty error}">
        <p class="alerta error" role="alert"><c:out value="${error}"/></p>
    </c:if>

    <div class="comercio">
        <p class="etiqueta">Vas a pagar a</p>
        <p class="nombre-comercio"><c:out value="${establecimiento.nombre}"/></p>
        <p class="ayuda">Moneda del comercio: <c:out value="${monedaComercio}"/></p>
    </div>

    <c:choose>
        <c:when test="${empty cuentas}">
            <p class="alerta error">No tiene cuentas activas para pagar.</p>
        </c:when>
        <c:otherwise>
            <form method="post" action="${pageContext.request.contextPath}/pago/confirmar" class="formulario"
                  id="formulario-pago">
                <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                <input type="hidden" name="contenidoQR" value="<c:out value='${contenidoQR}'/>">
                <input type="hidden" name="clave_idempotencia" value="<c:out value='${claveIdempotencia}'/>">

                <label>Cuenta de origen
                    <select name="idCuenta" required>
                        <c:forEach var="cuenta" items="${cuentas}">
                            <option value="${cuenta.idCuenta}">
                                <c:out value="${cuenta.numeroCuenta}"/> &middot;
                                <c:out value="${cuenta.moneda}"/> <c:out value="${cuenta.saldo}"/>
                            </option>
                        </c:forEach>
                    </select>
                </label>

                <label>Importe
                    <input type="text" name="importe" inputmode="decimal" required maxlength="12"
                           pattern="[0-9]+([.,][0-9]{1,2})?" placeholder="0.00" autocomplete="off">
                </label>

                <button type="submit" class="boton">Pagar</button>
                <a class="enlace" href="${pageContext.request.contextPath}/pago/qr">Cancelar</a>
            </form>
        </c:otherwise>
    </c:choose>
</section>

<script src="${pageContext.request.contextPath}/js/qr.js"></script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
