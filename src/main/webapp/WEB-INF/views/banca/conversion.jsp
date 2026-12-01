<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Conversión de moneda"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<section class="tarjeta conversion-panel">
    <p class="eyebrow">CONSULTA INFORMATIVA</p>
    <h1>Conversión de moneda</h1>
    <p>Consulta el equivalente de una cuenta usando la tasa de referencia de Frankfurter. Esta operación no modifica tu saldo.</p>

    <c:if test="${not empty avisoCuentas}"><p class="alerta"><c:out value="${avisoCuentas}"/></p></c:if>
    <c:if test="${not empty errorConversion}"><p class="alerta error" role="alert"><c:out value="${errorConversion}"/></p></c:if>

    <form class="formulario conversion-form" method="post" action="${pageContext.request.contextPath}/conversion">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <label>Cuenta
            <select name="idCuenta" required <c:if test="${empty cuentas}">disabled</c:if>>
                <c:forEach var="cuenta" items="${cuentas}">
                    <option value="${cuenta.idCuenta}">
                        <c:out value="${cuenta.numeroCuenta}"/> · <c:out value="${cuenta.tipo}"/> ·
                        <c:out value="${cuenta.saldo}"/> <c:out value="${cuenta.moneda}"/>
                    </option>
                </c:forEach>
            </select>
        </label>
        <label>Moneda destino
            <select name="monedaDestino" required>
                <option value="EUR">EUR · Euro</option>
                <option value="USD">USD · Dólar estadounidense</option>
                <option value="GBP">GBP · Libra esterlina</option>
                <option value="JPY">JPY · Yen japonés</option>
                <option value="CAD">CAD · Dólar canadiense</option>
                <option value="MXN">MXN · Peso mexicano</option>
                <option value="AUD">AUD · Dólar australiano</option>
                <option value="CHF">CHF · Franco suizo</option>
                <option value="BRL">BRL · Real brasileño</option>
                <option value="CNY">CNY · Yuan chino</option>
            </select>
        </label>
        <button class="boton" type="submit" <c:if test="${empty cuentas}">disabled</c:if>>Consultar tasa</button>
    </form>

    <c:if test="${not empty resultado}">
        <section class="conversion-resultado" aria-live="polite">
            <h2>Resultado</h2>
            <p>Cuenta <strong><c:out value="${resultado.numeroCuenta}"/></strong></p>
            <p>Saldo original: <strong><c:out value="${resultado.saldoOriginal}"/> <c:out value="${resultado.monedaOrigen}"/></strong></p>
            <c:choose>
                <c:when test="${resultado.tasaDisponible}">
                    <c:choose>
                        <c:when test="${resultado.monedaOrigen == resultado.monedaDestino}">
                            <p>Las monedas son iguales; el importe se mantiene sin consultar el servicio externo.</p>
                        </c:when>
                        <c:otherwise>
                            <p>Tasa: 1 <c:out value="${resultado.monedaOrigen}"/> = <c:out value="${resultado.tasa}"/> <c:out value="${resultado.monedaDestino}"/></p>
                            <p>Fecha de referencia: <c:out value="${resultado.fechaTasa}"/></p>
                        </c:otherwise>
                    </c:choose>
                    <p>Equivalente informativo: <strong><c:out value="${resultado.saldoConvertido}"/> <c:out value="${resultado.monedaDestino}"/></strong></p>
                </c:when>
                <c:otherwise>
                    <p class="alerta error" role="status">No fue posible obtener la tasa de cambio en este momento. Tu saldo permanece en <c:out value="${resultado.monedaOrigen}"/> <c:out value="${resultado.saldoOriginal}"/>.</p>
                </c:otherwise>
            </c:choose>
        </section>
    </c:if>
</section>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/conversion.css">
<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
