<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Panel"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<h1>Hola, <c:out value="${sessionScope.nombreCliente}"/></h1>

<%-- Integrante A: aquí va el resumen de cuentas y saldos (atributo "cuentas"). --%>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/banca.css">

<section class="resumen-banca">
    <div class="resumen-cabecera">
        <h2>Mis cuentas</h2>
        <a class="boton pequeno" href="${pageContext.request.contextPath}/cuentas">Ver todas</a>
    </div>

    <c:if test="${not empty errorResumen}">
        <p class="alerta error"><c:out value="${errorResumen}"/></p>
    </c:if>

    <c:choose>
        <c:when test="${empty cuentas}">
            <p class="tarjeta">Todavía no tiene cuentas registradas.</p>
        </c:when>
        <c:otherwise>
            <div class="totales">
                <c:forEach var="total" items="${totales}">
                    <div class="total">
                        <span class="moneda"><c:out value="${total.key}"/></span>
                        <strong class="monto"><c:out value="${total.value}"/></strong>
                        <span class="rotulo">Saldo total</span>
                    </div>
                </c:forEach>
            </div>

            <div class="tabla-scroll">
                <table class="tabla-banca">
                    <thead>
                    <tr>
                        <th>Cuenta</th>
                        <th>Tipo</th>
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
                            <td class="monto"><c:out value="${cuenta.saldo}"/> <c:out value="${cuenta.moneda}"/></td>
                            <td>
                                <span class="estado ${cuenta.estado == 'ACTIVA' ? 'activo' : 'inactivo'}">
                                    <c:out value="${cuenta.estado}"/>
                                </span>
                            </td>
                            <td>
                                <a class="boton pequeno"
                                   href="${pageContext.request.contextPath}/movimientos?idCuenta=${cuenta.idCuenta}">
                                    Movimientos
                                </a>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<section class="modulos">
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/cuentas">
        <h2>Cuentas y movimientos</h2>
        <p>Saldos, depósitos, retiros e historial.</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/conversion">
        <h2>Conversión de moneda</h2>
        <p>Tu saldo en otras monedas (Frankfurter).</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/pago/qr">
        <h2>Pagar con QR</h2>
        <p>Escanea el código del comercio y paga.</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/pagos/historial">
        <h2>Mis pagos QR</h2>
        <p>Historial y comprobantes.</p>
    </a>
    <a class="tarjeta modulo" href="${pageContext.request.contextPath}/agencias">
        <h2>Agencias y rutas</h2>
        <p>Encuentra la agencia más cercana y la mejor ruta.</p>
    </a>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
