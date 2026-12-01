<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Administrar agencias"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<section class="pagina-admin-agencias">
    <h1>Administrar agencias</h1>
    <c:if test="${param.resultado == 'ok'}"><p class="aviso aviso-ok" role="status">Cambios guardados.</p></c:if>
    <c:if test="${param.resultado == 'error'}"><p class="aviso aviso-error" role="alert"><c:out value="${param.detalle}" default="No se pudo guardar. Revisa los datos e inténtalo otra vez."/></p></c:if>

    <section class="tarjeta formulario-agencia">
        <h2>Registrar agencia</h2>
        <form method="post" action="${pageContext.request.contextPath}/admin/agencias" class="form-grid">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <input type="hidden" name="accion" value="crear">
            <label>Código<input name="codigo" maxlength="15" required placeholder="AGE007"></label>
            <label>Nombre<input name="nombre" maxlength="100" required></label>
            <label>Dirección<input name="direccion" maxlength="200" required></label>
            <label>Ciudad<input name="ciudad" maxlength="80" required></label>
            <label>Provincia<input name="provincia" maxlength="80" required></label>
            <label>Teléfono<input name="telefono" maxlength="20"></label>
            <label>Correo<input name="correo" type="email" maxlength="120"></label>
            <label>Latitud<input name="latitud" type="number" min="-90" max="90" step="0.0000001" required></label>
            <label>Longitud<input name="longitud" type="number" min="-180" max="180" step="0.0000001" required></label>
            <label>Horario<input name="horario" maxlength="150"></label>
            <label class="ancho-completo">Servicios<input name="servicios" maxlength="500"></label>
            <div class="ancho-completo"><button class="boton" type="submit">Guardar agencia</button></div>
        </form>
    </section>

    <section class="tarjeta tabla-agencias">
        <h2>Agencias registradas</h2>
        <div class="tabla-desborde"><table>
            <thead><tr><th>Código</th><th>Agencia</th><th>Ciudad</th><th>Coordenadas</th><th>Estado</th><th>Acción</th></tr></thead>
            <tbody>
            <c:forEach var="agencia" items="${agencias}">
                <tr>
                    <td><c:out value="${agencia.codigo}"/></td>
                    <td><c:out value="${agencia.nombre}"/></td>
                    <td><c:out value="${agencia.ciudad}"/></td>
                    <td><c:out value="${agencia.latitud}"/>, <c:out value="${agencia.longitud}"/></td>
                    <td><c:out value="${agencia.estado}"/></td>
                    <td>
                        <form method="post" action="${pageContext.request.contextPath}/admin/agencias">
                            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                            <input type="hidden" name="accion" value="estado">
                            <input type="hidden" name="id" value="${agencia.idAgencia}">
                            <c:choose>
                                <c:when test="${agencia.estado == 'ACTIVA'}"><input type="hidden" name="estado" value="INACTIVA"><button class="boton boton-secundario" type="submit">Desactivar</button></c:when>
                                <c:otherwise><input type="hidden" name="estado" value="ACTIVA"><button class="boton boton-secundario" type="submit">Activar</button></c:otherwise>
                            </c:choose>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table></div>
    </section>
</section>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
