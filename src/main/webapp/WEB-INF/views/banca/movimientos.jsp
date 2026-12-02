<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Movimientos"/>
<c:set var="css" value="banca"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<a class="volver" href="${base}/cuentas"><svg class="ico" aria-hidden="true"><use href="#i-izq"/></svg>Cuentas</a>

<div class="pagina-cab"><h1>Movimientos</h1></div>

<c:if test="${resultado == 'ok'}">
    <p class="alerta exito" role="status">Operación registrada correctamente.</p>
</c:if>
<c:if test="${resultado == 'error' and not empty motivo}">
    <p class="alerta error" role="alert"><c:out value="${motivo}"/></p>
</c:if>
<c:if test="${not empty error}">
    <p class="alerta error" role="alert"><c:out value="${error}"/></p>
</c:if>

<c:if test="${not empty cuenta}">
    <section class="cuenta-resumen">
        <div>
            <div class="num-cuenta">
                <span class="num"><c:out value="${cuenta.tipo}"/> · <c:out value="${cuenta.numeroCuenta}"/></span>
                <span class="estado ${cuenta.estado == 'ACTIVA' ? 'activo' : 'inactivo'}"><c:out value="${cuenta.estado == 'ACTIVA' ? 'Activa' : 'Inactiva'}"/></span>
            </div>
            <strong class="saldo monto">
                <fmt:formatNumber value="${cuenta.saldo}" minFractionDigits="2" maxFractionDigits="2"/>
                <small><c:out value="${cuenta.moneda}"/></small>
            </strong>
            <span class="rotulo">Saldo disponible</span>
        </div>
    </section>

    <c:choose>
        <c:when test="${cuenta.estado != 'ACTIVA'}">
            <p class="alerta error">Esta cuenta está inactiva y no admite depósitos ni retiros. Consulta en una agencia cómo reactivarla.</p>
        </c:when>
        <c:otherwise>
            <section class="panel" aria-labelledby="t-operacion">
                <h2 id="t-operacion">Registrar una operación</h2>
                <form method="post" action="${base}/movimientos" class="operacion" id="form-operacion">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="idCuenta" value="${cuenta.idCuenta}">
                    <fieldset>
                        <legend>Operación</legend>
                        <div class="segmentado">
                            <label><input type="radio" name="tipo" value="DEPOSITO" checked><span>Depósito</span></label>
                            <label><input type="radio" name="tipo" value="RETIRO"><span>Retiro</span></label>
                        </div>
                    </fieldset>
                    <label class="valor">Valor en <c:out value="${cuenta.moneda}"/>
                        <input type="number" name="valor" step="0.01" min="0.01" required placeholder="0.00" inputmode="decimal">
                    </label>
                    <button type="submit" class="boton">Registrar operación</button>
                </form>
                <p class="nota">El valor debe ser mayor que cero. En un retiro, el saldo debe alcanzar.</p>
            </section>
        </c:otherwise>
    </c:choose>

    <section class="panel panel-sin-relleno separado" aria-labelledby="t-hist">
        <div class="panel-cab"><h2 id="t-hist">Historial</h2></div>
        <c:choose>
            <c:when test="${empty movimientos}">
                <div class="vacio">
                    <svg class="ico" aria-hidden="true"><use href="#i-recibo"/></svg>
                    <strong>Sin movimientos todavía</strong>
                    <p>Cuando registres un depósito, un retiro o un pago, aparecerá aquí.</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="tabla-scroll">
                    <table class="tabla-apilada">
                        <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Movimiento</th>
                            <th class="monto">Valor</th>
                            <th class="monto">Saldo resultante</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="movimiento" items="${movimientos}">
                            <c:set var="esEntrada" value="${movimiento.tipo == 'DEPOSITO' or fn:endsWith(movimiento.tipo, '_ENTRADA')}"/>
                            <tr>
                                <td data-label="Fecha" class="mov-fecha"><c:out value="${movimiento.fecha}"/></td>
                                <td data-label="Movimiento">
                                    <span class="mov-tipo">
                                        <strong>
                                            <c:choose>
                                                <c:when test="${movimiento.tipo == 'DEPOSITO'}">Depósito</c:when>
                                                <c:when test="${movimiento.tipo == 'RETIRO'}">Retiro</c:when>
                                                <c:when test="${movimiento.tipo == 'PAGO_QR_SALIDA'}">Pago con QR</c:when>
                                                <c:when test="${movimiento.tipo == 'PAGO_QR_ENTRADA'}">Cobro con QR</c:when>
                                                <c:when test="${movimiento.tipo == 'REVERSO_QR_ENTRADA'}">Devolución de pago</c:when>
                                                <c:when test="${movimiento.tipo == 'REVERSO_QR_SALIDA'}">Reverso de cobro</c:when>
                                                <c:otherwise><c:out value="${movimiento.tipo}"/></c:otherwise>
                                            </c:choose>
                                        </strong>
                                        <small><c:out value="${movimiento.descripcion}"/></small>
                                    </span>
                                </td>
                                <td data-label="Valor" class="monto mov-valor ${esEntrada ? 'entrada' : 'salida'}">
                                    <c:out value="${esEntrada ? '+' : '−'}"/><fmt:formatNumber value="${movimiento.valor}" minFractionDigits="2" maxFractionDigits="2"/>
                                </td>
                                <td data-label="Saldo" class="monto">
                                    <fmt:formatNumber value="${movimiento.saldoResultante}" minFractionDigits="2" maxFractionDigits="2"/>
                                    <c:out value="${cuenta.moneda}"/>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </section>
</c:if>

<script>
    // El envío se bloquea mientras se procesa, para no repetir una operación con un doble clic.
    var formOp = document.getElementById("form-operacion");
    if (formOp) formOp.addEventListener("submit", function (e) {
        var b = formOp.querySelector("button[type=submit]");
        if (b.getAttribute("aria-busy") === "true") { e.preventDefault(); return; }
        b.setAttribute("aria-busy", "true");
    });
</script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
