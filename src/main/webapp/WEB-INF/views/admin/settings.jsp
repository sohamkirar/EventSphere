<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>System Settings - EventSphere Admin</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-light">

    <!-- Top Navigation -->
    <nav class="navbar navbar-expand-lg navbar-custom">
        <div class="container">
            <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/admin/dashboard">
                <i class="bi bi-shield-lock-fill text-danger"></i>
                <span>Event<b>Sphere</b> <small class="badge bg-danger-subtle text-danger ms-1 fs-6">Admin</small></span>
            </a>
            <div class="d-flex align-items-center gap-3">
                <div class="d-none d-md-block text-end">
                    <div class="fw-semibold text-dark small"><c:out value="${sessionScope.user.name}" /></div>
                    <div class="text-muted" style="font-size: 0.75rem;"><c:out value="${sessionScope.user.email}" /></div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">
                    <i class="bi bi-box-arrow-right me-1"></i> Sign Out
                </a>
            </div>
        </div>
    </nav>

    <!-- Admin Navigation Bar -->
    <div class="bg-white border-bottom shadow-sm mb-4">
        <div class="container">
            <ul class="nav nav-pills py-2 gap-1">
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/dashboard">
                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/users">
                        <i class="bi bi-people-fill me-1"></i> Users
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/events">
                        <i class="bi bi-calendar-check-fill me-1"></i> Event Approvals
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/statistics">
                        <i class="bi bi-graph-up-arrow me-1"></i> Statistics
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link active bg-primary" href="${pageContext.request.contextPath}/admin/settings">
                        <i class="bi bi-gear-fill me-1"></i> System Settings
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/activity">
                        <i class="bi bi-activity me-1"></i> Activity Logs
                    </a>
                </li>
            </ul>
        </div>
    </div>

    <!-- Main Content -->
    <main class="container mb-5">

        <!-- Alerts -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> <c:out value="${sessionScope.successMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("successMessage"); %>
        </c:if>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> <c:out value="${sessionScope.errorMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("errorMessage"); %>
        </c:if>

        <!-- Page Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold mb-1">System Settings &amp; Platform Configuration</h3>
                <p class="text-muted small mb-0">Fine-tune global platform behavioral flags, registration policies, and localization parameters.</p>
            </div>
        </div>

        <form action="${pageContext.request.contextPath}/admin/settings" method="post">
            <div class="card border-0 shadow-sm rounded-4 mb-4">
                <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                    <h6 class="fw-bold mb-0 text-dark">
                        <i class="bi bi-sliders me-2 text-primary"></i> Global System Parameters
                    </h6>
                    <span class="badge bg-light text-muted border">Live Database Configuration</span>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="ps-4" style="width: 25%;">Configuration Key</th>
                                    <th style="width: 35%;">Parameter Value</th>
                                    <th style="width: 30%;">Description &amp; Impact</th>
                                    <th class="text-end pe-4" style="width: 10%;">Last Updated</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="set" items="${settings}">
                                    <tr>
                                        <td class="ps-4">
                                            <code class="fw-bold text-primary"><c:out value="${set.settingKey}" /></code>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${set.settingValue == 'true' || set.settingValue == 'false' || set.settingKey == 'allow_user_registration' || set.settingKey == 'event_auto_approval'}">
                                                    <select class="form-select form-select-sm" name="setting_${set.settingKey}">
                                                        <option value="true" ${set.settingValue == 'true' ? 'selected' : ''}>Enabled (true)</option>
                                                        <option value="false" ${set.settingValue == 'false' ? 'selected' : ''}>Disabled (false)</option>
                                                    </select>
                                                </c:when>
                                                <c:otherwise>
                                                    <input type="text" class="form-control form-control-sm"
                                                           name="setting_${set.settingKey}"
                                                           value="<c:out value="${set.settingValue}" />" required>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="small text-muted">
                                            <c:out value="${set.description != null ? set.description : 'System parameter controlling platform behavior.'}" />
                                        </td>
                                        <td class="text-end pe-4 small text-muted">
                                            <c:out value="${set.updatedAt != null ? set.updatedAt : 'Init'}" />
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
                <div class="card-footer bg-white border-0 py-3 text-end">
                    <button type="submit" class="btn btn-primary px-4">
                        <i class="bi bi-save me-1"></i> Save Platform Configurations
                    </button>
                </div>
            </div>
        </form>

    </main>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
