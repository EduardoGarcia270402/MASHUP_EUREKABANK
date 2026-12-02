<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Cuentas"/>
<c:set var="css" value="banca"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Cuentas</h1>
        <p>Elige una cuenta para ver sus movimientos y registrar un depósito o un retiro.</p>
    </div>
</div>

<c:if test="${not empty error}">
    <p class="alerta error" role="alert"><c:out value="${error}"/></p>
</c:if>
<c:if test="${resultado == 'error' and not empty motivo}">
    <p class="alerta error" role="alert"><c:out value="${motivo}"/></p>
</c:if>

<c:choose>
    <c:when test="${empty cuentas}">
        <section class="panel">
            <div class="vacio">
                <svg class="ico" aria-hidden="true"><use href="#i-cuentas"/></svg>
                <strong>Todavía no tienes cuentas</strong>
                <p>Cuando el banco abra una a tu nombre, la verás aquí con su saldo.</p>
            </div>
        </section>
    </c:when>
    <c:otherwise>
        <section class="totales escalonado" aria-labelledby="t-total">
            <h2 id="t-total" class="totales-titulo">Saldo total</h2>
            <c:forEach var="total" items="${totales}" varStatus="s">
                <div class="total" style="--i:${s.index}">
                    <span class="total-moneda"><c:out value="${total.key}"/></span>
                    <strong class="total-valor monto"><fmt:formatNumber value="${total.value}" minFractionDigits="2" maxFractionDigits="2"/></strong>
                </div>
            </c:forEach>
        </section>

        <section class="panel panel-sin-relleno">
            <div class="tabla-scroll">
                <table class="tabla-apilada">
                    <thead>
                    <tr>
                        <th>Número de cuenta</th>
                        <th>Tipo</th>
                        <th>Estado</th>
                        <th class="monto">Saldo</th>
                        <th><span class="sr-only">Acciones</span></th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="cuenta" items="${cuentas}">
                        <tr>
                            <td data-label="Cuenta" class="num"><c:out value="${cuenta.numeroCuenta}"/></td>
                            <td data-label="Tipo"><c:out value="${cuenta.tipo}"/></td>
                            <td data-label="Estado">
                                <span class="estado ${cuenta.estado == 'ACTIVA' ? 'activo' : 'inactivo'}">
                                    <c:out value="${cuenta.estado == 'ACTIVA' ? 'Activa' : 'Inactiva'}"/>
                                </span>
                            </td>
                            <td data-label="Saldo" class="monto">
                                <fmt:formatNumber value="${cuenta.saldo}" minFractionDigits="2" maxFractionDigits="2"/>
                                <c:out value="${cuenta.moneda}"/>
                            </td>
                            <td class="sin-etiqueta">
                                <a class="boton secundario pequeno" href="${base}/movimientos?idCuenta=${cuenta.idCuenta}">
                                    Movimientos<span class="sr-only"> de la cuenta <c:out value="${cuenta.numeroCuenta}"/></span>
                                    <svg class="ico" aria-hidden="true" style="width:1rem;height:1rem"><use href="#i-der"/></svg>
                                </a>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
