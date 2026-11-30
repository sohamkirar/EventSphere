<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Access Denied — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5 d-flex align-items-center justify-content-center" style="min-height: calc(100vh - 200px);">
        <div class="es-panel-glass p-4 p-md-5 text-center" style="max-width: 520px; width: 100%;">
            <div class="es-category-icon mx-auto mb-4" style="width: 64px; height: 64px; background: rgba(239,68,68,0.16); border-color: rgba(239,68,68,0.35); color: #fca5a5;">
                <i class="bi bi-shield-x fs-2"></i>
            </div>
            <h1 class="es-display fw-bold h3 text-white mb-2">Access Denied</h1>
            <p class="small mb-4" style="color: var(--es-text-muted); line-height: 1.65;">
                You do not possess the required authorization permissions to access this resource.
            </p>

            <c:if test="${not empty sessionScope.user}">
                <div class="p-3 rounded-3 small mb-4" style="background: rgba(255,255,255,0.04); border: 1px solid var(--es-border); color: var(--es-text-soft);">
                    Signed in as <strong><c:out value="${sessionScope.user.name}" /></strong>
                    (<span style="color: #d8b4fe;"><c:out value="${sessionScope.user.role.displayName}" /></span>)
                </div>

                <div class="d-flex flex-wrap justify-content-center gap-2">
                    <a href="${pageContext.request.contextPath}${sessionScope.user.role.dashboardUrl}" class="es-btn es-btn-primary es-btn-sm">
                        <i class="bi bi-grid-1x2-fill"></i> Return to Dashboard
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="es-btn es-btn-danger-glass es-btn-sm">
                        <i class="bi bi-box-arrow-right"></i> Sign Out
                    </a>
                </div>
            </c:if>

            <c:if test="${empty sessionScope.user}">
                <a href="${pageContext.request.contextPath}/login" class="es-btn es-btn-primary es-btn-sm">
                    <i class="bi bi-box-arrow-in-right"></i> Go to Sign In
                </a>
            </c:if>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
