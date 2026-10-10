<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Server Error - EventSphere</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-light d-flex align-items-center justify-content-center min-vh-100">
    <div class="container text-center py-5">
        <div class="row justify-content-center">
            <div class="col-md-7 col-lg-5">
                <div class="card border-0 shadow rounded-4 p-4 p-md-5">
                    <div class="mb-4">
                        <div class="d-inline-flex p-3 bg-danger bg-opacity-10 text-danger rounded-circle">
                            <i class="bi bi-exclamation-triangle-fill fs-1"></i>
                        </div>
                    </div>
                    <h3 class="fw-bold mb-2">Unexpected System Error</h3>
                    <p class="text-muted small mb-4">
                        An error occurred while processing your request. The system administrator has been notified via diagnostic telemetry.
                    </p>
                    <c:if test="${not empty pageContext.exception}">
                        <div class="alert alert-danger text-start small mb-4">
                            <strong>Diagnostic:</strong> <c:out value="${pageContext.exception.message}" />
                        </div>
                    </c:if>
                    <div class="d-flex justify-content-center gap-2">
                        <a href="javascript:history.back()" class="btn btn-outline-secondary btn-sm px-3">
                            <i class="bi bi-arrow-left me-1"></i> Go Back
                        </a>
                        <c:choose>
                            <c:when test="${sessionScope.user.role == 'ADMIN'}">
                                <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary btn-sm px-3">
                                    <i class="bi bi-speedometer2 me-1"></i> Admin Dashboard
                                </a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/" class="btn btn-primary btn-sm px-3">
                                    <i class="bi bi-house-door me-1"></i> Home
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
