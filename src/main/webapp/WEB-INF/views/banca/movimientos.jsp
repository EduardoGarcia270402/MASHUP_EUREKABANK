<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="titulo" value="Movimientos"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/banca.css">

<a class="volver" href="${pageContext.request.contextPath}/cuentas">&larr; Volver a mis cuentas</a>

<h1>Movimientos</h1>

<c:if test="${resultado == 'ok'}">
    <p class="alerta exito">Operación registrada correctamente.</p>
</c:if>
<c:if test="${resultado == 'error' and not empty motivo}">
    <p class="alerta error"><c:out value="${motivo}"/></p>
</c:if>
<c:if test="${not empty error}">
    <p class="alerta error"><c:out value="${error}"/></p>
</c:if>

<c:if test="${not empty cuenta}">
    <section class="tarjeta resumen-cuenta">
        <div>
            <span class="rotulo">Cuenta</span>
            <strong><c:out value="${cuenta.numeroCuenta}"/></strong>
            <span class="tipo"><c:out value="${cuenta.tipo}"/></span>
        </div>
        <div>
            <span class="rotulo">Saldo disponible</span>
            <strong class="monto grande">
                <fmt:formatNumber value="${cuenta.saldo}" type="number"
                    minFractionDigits="2" maxFractionDigits="2"/>
                <c:out value="${cuenta.moneda}"/>
            </strong>
        </div>
        <div>
            <span class="rotulo">Estado</span>
            <span class="estado ${cuenta.estado == 'ACTIVA' ? 'activo' : 'inactivo'}">
                <c:out value="${cuenta.estado}"/>
            </span>
        </div>
    </section>

    <c:if test="${cuenta.estado != 'ACTIVA'}">
        <p class="alerta error">Esta cuenta está inactiva: no admite depósitos ni retiros.</p>
    </c:if>

    <section class="tarjeta">
        <h2>Depósito o retiro</h2>
        <form method="post" action="${pageContext.request.contextPath}/movimientos"
              class="formulario en-linea">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <input type="hidden" name="idCuenta" value="${cuenta.idCuenta}">
            <label>Tipo
                <select name="tipo" required>
                    <option value="DEPOSITO">Depósito</option>
                    <option value="RETIRO">Retiro</option>
                </select>
            </label>
            <label>Valor (<c:out value="${cuenta.moneda}"/>)
                <input type="number" name="valor" step="0.01" required
                       placeholder="0.00" inputmode="decimal">
            </label>
            <button type="submit" class="boton">Registrar</button>
        </form>
        <p class="nota">El valor debe ser mayor que cero. En un retiro, el saldo debe alcanzar.</p>
    </section>

    <section class="tarjeta">
        <h2>Historial de movimientos</h2>
        <c:choose>
            <c:when test="${empty movimientos}">
                <p>Esta cuenta todavía no tiene movimientos.</p>
            </c:when>
            <c:otherwise>
                <div class="tabla-scroll">
                    <table class="tabla-banca">
                        <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Tipo</th>
                            <th class="monto">Valor</th>
                            <th>Descripción</th>
                            <th class="monto">Saldo resultante</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="movimiento" items="${movimientos}">
                            <tr>
                                <td><c:out value="${movimiento.fecha}"/></td>
                                <td>
                                    <span class="etiqueta ${movimiento.tipo == 'DEPOSITO' ? 'entrada' : 'salida'}">
                                        <c:out value="${movimiento.tipo}"/>
                                    </span>
                                </td>
                                <td class="monto">
                                    <fmt:formatNumber value="${movimiento.valor}" type="number"
                                        minFractionDigits="2" maxFractionDigits="2"/>
                                </td>
                                <td><c:out value="${movimiento.descripcion}"/></td>
                                <td class="monto">
                                    <fmt:formatNumber value="${movimiento.saldoResultante}" type="number"
                                        minFractionDigits="2" maxFractionDigits="2"/>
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

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
