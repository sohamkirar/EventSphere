<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Unexpected Error — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5 d-flex align-items-center justify-content-center" style="min-height: calc(100vh - 200px);">
        <div class="es-panel-glass p-4 p-md-5 text-center" style="max-width: 520px; width: 100%;">
            <div class="es-category-icon mx-auto mb-4" style="width: 64px; height: 64px; background: rgba(239,68,68,0.16); border-color: rgba(239,68,68,0.35); color: #fca5a5;">
                <i class="bi bi-exclamation-triangle-fill fs-2"></i>
            </div>
            <h1 class="es-display fw-bold h3 text-white mb-2">Unexpected System Error</h1>
            <p class="small mb-4" style="color: var(--es-text-muted); line-height: 1.65;">
                We encountered an issue while processing your request. Please try again or return to the homepage.
            </p>
            <div class="d-flex flex-wrap justify-content-center gap-2">
                <a href="javascript:history.back()" class="es-btn es-btn-glass es-btn-sm">
                    <i class="bi bi-arrow-left"></i> Go Back
                </a>
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <a href="${pageContext.request.contextPath}${sessionScope.user.role.dashboardUrl}" class="es-btn es-btn-primary es-btn-sm">
                            <i class="bi bi-grid-1x2-fill"></i> Return to Dashboard
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/" class="es-btn es-btn-primary es-btn-sm">
                            <i class="bi bi-house-door"></i> Home
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
