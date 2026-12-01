<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Agencias y rutas"/>
<%@ include file="/WEB-INF/views/fragmentos/header.jsp" %>

<section class="mapa-encabezado">
    <div>
        <p class="eyebrow">EUREKABANK</p>
        <h1>Encuentra una agencia</h1>
        <p>Compara rutas desde tu ubicación y elige la que prefieras.</p>
    </div>
    <button class="boton" id="btn-ubicacion" type="button">Usar mi ubicación</button>
</section>

<div id="mapa-app"
     class="mapa-app"
     data-api-url="<c:out value='${agenciasApiUrl}'/>"
     data-osrm-url="<c:out value='${osrmUrl}'/>">
    <aside class="mapa-panel" aria-label="Agencias y rutas">
        <div class="panel-seccion">
            <h2>Agencias activas</h2>
            <p id="estado-mapa" class="texto-ayuda" role="status">Cargando agencias…</p>
            <label class="sr-only" for="buscar-agencia">Buscar agencia o ciudad</label>
            <input id="buscar-agencia" type="search" placeholder="Buscar agencia o ciudad">
            <div id="lista-agencias" class="lista-agencias"></div>
        </div>
        <div class="panel-seccion rutas-seccion">
            <div class="titulo-rutas">
                <div><h2>Rutas</h2><p id="origen-estado" class="texto-ayuda">Comparte tu ubicación para calcular rutas.</p></div>
                <button class="boton boton-secundario" id="btn-rutas" type="button" disabled>Calcular</button>
            </div>
            <div id="resultados-rutas" class="resultados-rutas"></div>
            <ol id="pasos-ruta" class="pasos-ruta" aria-label="Instrucciones de ruta"></ol>
        </div>
    </aside>
    <div id="mapa" class="mapa" aria-label="Mapa de agencias"></div>
</div>
<p class="nota-mapa">Si no permites compartir tu ubicación, puedes hacer clic en el mapa para marcar un punto de origen.</p>

<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
      integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="">
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
        integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/mapa.css">
<script src="${pageContext.request.contextPath}/js/mapa.js" defer></script>

<%@ include file="/WEB-INF/views/fragmentos/footer.jsp" %>
