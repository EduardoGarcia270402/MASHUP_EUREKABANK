<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:choose>
<c:when test="${not empty sessionScope.idCliente}">
        </main>
        <footer class="pie">Prototipo académico. No procesa dinero real.</footer>
    </div>
</div>
</c:when>
<c:otherwise>
    </main>
</c:otherwise>
</c:choose>
</body>
</html>
