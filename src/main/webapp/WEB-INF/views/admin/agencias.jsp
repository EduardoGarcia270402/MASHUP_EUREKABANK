<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Administrar agencias"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<div class="pagina-cab">
    <div>
        <h1>Editar agencias</h1>
        <p>Las agencias activas aparecen en el mapa de los clientes. Una agencia inactiva se oculta sin borrarse.</p>
    </div>
</div>

<c:if test="${param.resultado == 'ok'}"><p class="alerta exito" role="status">Cambios guardados.</p></c:if>
<c:if test="${param.resultado == 'error'}"><p class="alerta error" role="alert"><c:out value="${param.detalle}" default="No se pudo guardar. Revisa los datos e inténtalo otra vez."/></p></c:if>

<section class="panel panel-sin-relleno" aria-labelledby="t-lista">
    <div class="panel-cab"><h2 id="t-lista">Agencias registradas</h2></div>
    <c:if test="${empty agencias}">
        <div class="vacio"><strong>Todavía no hay agencias</strong><p>Registra la primera con el formulario de abajo y aparecerá en el mapa de los clientes.</p></div>
    </c:if>
    <div class="tabla-scroll">
        <table class="tabla-apilada">
            <thead><tr><th>Código</th><th>Agencia</th><th>Ciudad</th><th>Coordenadas</th><th>Estado</th><th><span class="sr-only">Acción</span></th></tr></thead>
            <tbody>
            <c:forEach var="agencia" items="${agencias}">
                <tr>
                    <td data-label="Código" class="num"><c:out value="${agencia.codigo}"/></td>
                    <td data-label="Agencia"><c:out value="${agencia.nombre}"/></td>
                    <td data-label="Ciudad"><c:out value="${agencia.ciudad}"/></td>
                    <td data-label="Coordenadas" class="num"><c:out value="${agencia.latitud}"/>, <c:out value="${agencia.longitud}"/></td>
                    <td data-label="Estado"><span class="estado ${agencia.estado == 'ACTIVA' ? 'activo' : 'neutro'}"><c:out value="${agencia.estado == 'ACTIVA' ? 'Activa' : 'Inactiva'}"/></span></td>
                    <td class="sin-etiqueta">
                        <form method="post" action="${base}/admin/agencias">
                            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                            <input type="hidden" name="accion" value="estado">
                            <input type="hidden" name="id" value="${agencia.idAgencia}">
                            <c:choose>
                                <c:when test="${agencia.estado == 'ACTIVA'}"><input type="hidden" name="estado" value="INACTIVA"><button class="boton secundario pequeno" type="submit">Desactivar<span class="sr-only"> <c:out value="${agencia.nombre}"/></span></button></c:when>
                                <c:otherwise><input type="hidden" name="estado" value="ACTIVA"><button class="boton secundario pequeno" type="submit">Activar<span class="sr-only"> <c:out value="${agencia.nombre}"/></span></button></c:otherwise>
                            </c:choose>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</section>

<section class="panel separado" aria-labelledby="t-nueva">
    <h2 id="t-nueva">Registrar una agencia</h2>
    <form method="post" action="${base}/admin/agencias" class="form-grid">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="crear">
        <label>Código<input name="codigo" maxlength="15" required placeholder="AGE007"></label>
        <label>Nombre<input name="nombre" maxlength="100" required></label>
        <label>Dirección<input name="direccion" maxlength="200" required></label>
        <label>Ciudad<input name="ciudad" maxlength="80" required></label>
        <label>Provincia<input name="provincia" maxlength="80" required></label>
        <label>Teléfono<input name="telefono" maxlength="20" inputmode="tel"></label>
        <label>Correo<input name="correo" type="email" maxlength="120"></label>
        <label>Horario<input name="horario" maxlength="150" placeholder="Lunes a viernes 09:00-17:00"></label>
        <label>Latitud<input name="latitud" type="number" min="-90" max="90" step="0.0000001" required placeholder="-0.2201640" inputmode="decimal"></label>
        <label>Longitud<input name="longitud" type="number" min="-180" max="180" step="0.0000001" required placeholder="-78.5123270" inputmode="decimal"></label>
        <label class="ancho-completo">Servicios<input name="servicios" maxlength="500" placeholder="Cajeros, depósitos, retiros"></label>
        <div class="ancho-completo form-acciones"><button class="boton" type="submit">Guardar agencia</button></div>
    </form>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
