<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Convertir moneda"/>
<c:set var="css" value="banca"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Convertir moneda</h1>
        <p>Consulta cuánto vale tu saldo en otra moneda con la tasa de referencia de Frankfurter. Es solo informativo: no modifica tu saldo.</p>
    </div>
</div>

<c:if test="${not empty avisoCuentas}"><p class="alerta"><c:out value="${avisoCuentas}"/></p></c:if>
<c:if test="${not empty errorConversion}"><p class="alerta error" role="alert"><c:out value="${errorConversion}"/></p></c:if>

<div class="conversion">
    <section class="panel" aria-labelledby="t-consulta">
        <h2 id="t-consulta">Consulta</h2>
        <form class="formulario" method="post" action="${base}/conversion" id="form-conversion">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <label>Cuenta
                <select name="idCuenta" required <c:if test="${empty cuentas}">disabled</c:if>>
                    <c:forEach var="cuenta" items="${cuentas}">
                        <option value="${cuenta.idCuenta}" <c:if test="${resultado.numeroCuenta == cuenta.numeroCuenta}">selected</c:if>>
                            <c:out value="${cuenta.tipo}"/> <c:out value="${cuenta.numeroCuenta}"/>, <c:out value="${cuenta.saldo}"/> <c:out value="${cuenta.moneda}"/>
                        </option>
                    </c:forEach>
                </select>
            </label>
            <label>Moneda destino
                <select name="monedaDestino" required>
                    <option value="EUR" <c:if test="${resultado.monedaDestino == 'EUR'}">selected</c:if>>EUR · Euro</option>
                    <option value="USD" <c:if test="${resultado.monedaDestino == 'USD'}">selected</c:if>>USD · Dólar estadounidense</option>
                    <option value="GBP" <c:if test="${resultado.monedaDestino == 'GBP'}">selected</c:if>>GBP · Libra esterlina</option>
                    <option value="JPY" <c:if test="${resultado.monedaDestino == 'JPY'}">selected</c:if>>JPY · Yen japonés</option>
                    <option value="CAD" <c:if test="${resultado.monedaDestino == 'CAD'}">selected</c:if>>CAD · Dólar canadiense</option>
                    <option value="MXN" <c:if test="${resultado.monedaDestino == 'MXN'}">selected</c:if>>MXN · Peso mexicano</option>
                    <option value="AUD" <c:if test="${resultado.monedaDestino == 'AUD'}">selected</c:if>>AUD · Dólar australiano</option>
                    <option value="CHF" <c:if test="${resultado.monedaDestino == 'CHF'}">selected</c:if>>CHF · Franco suizo</option>
                    <option value="BRL" <c:if test="${resultado.monedaDestino == 'BRL'}">selected</c:if>>BRL · Real brasileño</option>
                    <option value="CNY" <c:if test="${resultado.monedaDestino == 'CNY'}">selected</c:if>>CNY · Yuan chino</option>
                </select>
            </label>
            <button class="boton" type="submit" id="btn-consultar" <c:if test="${empty cuentas}">disabled</c:if>>Consultar tasa</button>
        </form>
    </section>

    <section class="panel conversion-resultado" aria-live="polite" aria-labelledby="t-resultado">
        <h2 id="t-resultado">Resultado</h2>
        <c:choose>
            <c:when test="${empty resultado}">
                <div class="vacio vacio-compacto">
                    <svg class="ico" aria-hidden="true"><use href="#i-cambio"/></svg>
                    <p>Elige una cuenta y una moneda para ver el equivalente de tu saldo.</p>
                </div>
            </c:when>
            <c:when test="${resultado.tasaDisponible}">
                <div class="equivalencia">
                    <div>
                        <span class="rotulo">Saldo en la cuenta <span class="num"><c:out value="${resultado.numeroCuenta}"/></span></span>
                        <span class="cifra monto"><c:out value="${resultado.saldoOriginal}"/> <small><c:out value="${resultado.monedaOrigen}"/></small></span>
                    </div>
                    <svg class="ico" aria-hidden="true"><use href="#i-der"/></svg>
                    <div class="destino">
                        <span class="rotulo">Equivale a</span>
                        <span class="cifra monto"><c:out value="${resultado.saldoConvertido}"/> <small><c:out value="${resultado.monedaDestino}"/></small></span>
                    </div>
                </div>
                <c:choose>
                    <c:when test="${resultado.monedaOrigen == resultado.monedaDestino}">
                        <p class="nota">Las dos monedas son iguales, así que el importe se mantiene y no se consultó el servicio externo.</p>
                    </c:when>
                    <c:otherwise>
                        <dl class="lider">
                            <div><dt>Tasa</dt><dd>1 <c:out value="${resultado.monedaOrigen}"/> = <span class="monto"><c:out value="${resultado.tasa}"/></span> <c:out value="${resultado.monedaDestino}"/></dd></div>
                            <div><dt>Fecha de referencia</dt><dd class="monto"><c:out value="${resultado.fechaTasa}"/></dd></div>
                        </dl>
                    </c:otherwise>
                </c:choose>
            </c:when>
            <c:otherwise>
                <p class="alerta error" role="alert">No pudimos obtener la tasa de cambio en este momento. Tu saldo sigue siendo <strong class="monto"><c:out value="${resultado.saldoOriginal}"/> <c:out value="${resultado.monedaOrigen}"/></strong>. Intenta de nuevo en unos minutos.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<script>
    // La consulta llama a un servicio externo y puede tardar unos segundos: se muestra que está en curso.
    var formConv = document.getElementById("form-conversion");
    if (formConv) formConv.addEventListener("submit", function (e) {
        var b = document.getElementById("btn-consultar");
        if (b.getAttribute("aria-busy") === "true") { e.preventDefault(); return; }
        b.setAttribute("aria-busy", "true");
        b.firstChild.nodeValue = "Consultando…";
    });
</script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
