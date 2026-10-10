<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Access Denied - EventSphere</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- EventSphere Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-light d-flex flex-column min-vh-100 justify-content-center align-items-center">

    <div class="card shadow-sm border p-4 text-center" style="max-width: 480px; border-radius: 16px;">
        <div class="mb-3">
            <span class="d-inline-flex align-items-center justify-content-center bg-danger bg-opacity-10 text-danger rounded-circle" style="width: 70px; height: 70px;">
                <i class="bi bi-shield-x fs-1"></i>
            </span>
        </div>
        <h3 class="fw-bold text-dark mb-2">Access Denied</h3>
        <p class="text-muted small mb-4">
            You do not possess the required authorization permissions to access this resource.
        </p>

        <c:if test="${not empty sessionScope.user}">
            <div class="alert alert-secondary py-2 small mb-4">
                Signed in as: <b><c:out value="${sessionScope.user.name}" /></b>
                (<span class="badge bg-dark"><c:out value="${sessionScope.user.role.displayName}" /></span>)
            </div>

            <div class="d-flex justify-content-center gap-2">
                <a href="${pageContext.request.contextPath}${sessionScope.user.role.dashboardUrl}" class="btn btn-primary btn-sm">
                    <i class="bi bi-speedometer2 me-1"></i> Return to Your Dashboard
                </a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">
                    <i class="bi bi-box-arrow-right me-1"></i> Sign Out
                </a>
            </div>
        </c:if>

        <c:if test="${empty sessionScope.user}">
            <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm">
                <i class="bi bi-box-arrow-in-right me-1"></i> Go to Sign In
            </a>
        </c:if>
    </div>

</body>
</html>
