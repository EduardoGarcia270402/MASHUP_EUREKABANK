<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="titulo" value="Mis cuentas"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/banca.css">

<h1>Mis cuentas</h1>

<c:if test="${not empty error}">
    <p class="alerta error"><c:out value="${error}"/></p>
</c:if>
<c:if test="${resultado == 'error' and not empty motivo}">
    <p class="alerta error"><c:out value="${motivo}"/></p>
</c:if>

<c:choose>
    <c:when test="${empty cuentas}">
        <section class="tarjeta">
            <p>Todavía no tiene cuentas registradas.</p>
        </section>
    </c:when>
    <c:otherwise>
        <section class="totales">
            <c:forEach var="total" items="${totales}">
                <div class="total">
                    <span class="moneda"><c:out value="${total.key}"/></span>
                    <strong class="monto"><fmt:formatNumber value="${total.value}" type="number"
                        minFractionDigits="2" maxFractionDigits="2"/></strong>
                    <span class="rotulo">Saldo total</span>
                </div>
            </c:forEach>
        </section>

        <div class="tabla-scroll">
            <table class="tabla-banca">
                <thead>
                <tr>
                    <th>Número de cuenta</th>
                    <th>Tipo</th>
                    <th>Moneda</th>
                    <th class="monto">Saldo</th>
                    <th>Estado</th>
                    <th></th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="cuenta" items="${cuentas}">
                    <tr>
                        <td><c:out value="${cuenta.numeroCuenta}"/></td>
                        <td><c:out value="${cuenta.tipo}"/></td>
                        <td><c:out value="${cuenta.moneda}"/></td>
                        <td class="monto"><fmt:formatNumber value="${cuenta.saldo}" type="number"
                            minFractionDigits="2" maxFractionDigits="2"/></td>
                        <td>
                            <span class="estado ${cuenta.estado == 'ACTIVA' ? 'activo' : 'inactivo'}">
                                <c:out value="${cuenta.estado}"/>
                            </span>
                        </td>
                        <td>
                            <a class="boton pequeno"
                               href="${pageContext.request.contextPath}/movimientos?idCuenta=${cuenta.idCuenta}">
                                Ver movimientos
                            </a>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
