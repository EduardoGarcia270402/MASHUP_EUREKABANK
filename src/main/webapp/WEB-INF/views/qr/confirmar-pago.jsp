<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Confirmar pago"/>
<c:set var="css" value="qr"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <h1>Confirma tu pago</h1>
</div>

<c:if test="${not empty error}">
    <p class="alerta error" role="alert"><c:out value="${error}"/></p>
</c:if>

<div class="confirmar">
    <section class="panel" aria-labelledby="t-pago">
        <div class="comercio">
            <span class="comercio-avatar" aria-hidden="true"><c:out value="${fn:toUpperCase(fn:substring(establecimiento.nombre, 0, 1))}"/></span>
            <div class="comercio-datos">
                <span>Vas a pagar a</span>
                <strong id="t-pago"><c:out value="${establecimiento.nombre}"/></strong>
                <span>Cobra en <c:out value="${monedaComercio}"/></span>
            </div>
        </div>

        <c:choose>
            <c:when test="${empty cuentas}">
                <p class="alerta error">No tienes cuentas activas para pagar. Consulta en una agencia cómo reactivar una.</p>
            </c:when>
            <c:otherwise>
                <form method="post" action="${base}/pago/confirmar" class="formulario" id="formulario-pago">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="contenidoQR" value="<c:out value='${contenidoQR}'/>">
                    <input type="hidden" name="clave_idempotencia" value="<c:out value='${claveIdempotencia}'/>">

                    <label>Pagar desde
                        <select name="idCuenta" required>
                            <c:forEach var="cuenta" items="${cuentas}">
                                <%-- Una cuenta en otra moneda no puede pagar a este comercio: se muestra, pero no se puede elegir --%>
                                <option value="${cuenta.idCuenta}" <c:if test="${cuenta.moneda != monedaComercio}">disabled</c:if>>
                                    <c:out value="${cuenta.numeroCuenta}"/> · <c:out value="${cuenta.saldo}"/> <c:out value="${cuenta.moneda}"/><c:if test="${cuenta.moneda != monedaComercio}"> (otra moneda)</c:if>
                                </option>
                            </c:forEach>
                        </select>
                    </label>

                    <label class="importe">Importe en <c:out value="${monedaComercio}"/>
                        <input type="text" name="importe" inputmode="decimal" required maxlength="12" autofocus
                               pattern="[0-9]+([.,][0-9]{1,2})?" placeholder="0.00" autocomplete="off">
                        <span class="moneda" aria-hidden="true"><c:out value="${monedaComercio}"/></span>
                    </label>

                    <div class="acciones-pago">
                        <button type="submit" class="boton ancho">Pagar</button>
                        <a class="enlace" href="${base}/pago/qr">Cancelar</a>
                    </div>
                </form>
            </c:otherwise>
        </c:choose>
    </section>

    <aside class="panel" aria-label="Antes de pagar">
        <h2>Antes de pagar</h2>
        <ul class="lista-simple">
            <li>Comprueba que el nombre del comercio sea el que esperas.</li>
            <li>El importe se debita de inmediato de la cuenta que elijas.</li>
            <li>Las dos cuentas deben usar la misma moneda.</li>
        </ul>
    </aside>
</div>

<script src="${base}/js/qr.js?v=3"></script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
