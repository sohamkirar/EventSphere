<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>System Activity &amp; Audit Logs - EventSphere Admin</title>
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
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/settings">
                        <i class="bi bi-gear-fill me-1"></i> System Settings
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link active bg-primary" href="${pageContext.request.contextPath}/admin/activity">
                        <i class="bi bi-activity me-1"></i> Activity Logs
                    </a>
                </li>
            </ul>
        </div>
    </div>

    <!-- Main Content -->
    <main class="container mb-5">

        <!-- Page Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold mb-1">System Activity Monitoring &amp; Audit Trail</h3>
                <p class="text-muted small mb-0">Immutable system telemetry logging administrative, security, and lifecycle events.</p>
            </div>
            <div>
                <span class="badge bg-secondary-subtle text-secondary fs-6 px-3 py-2 border">
                    <i class="bi bi-database me-1"></i> Total Events Logged: <b>${totalLogs}</b>
                </span>
            </div>
        </div>

        <!-- Activity Logs Table Card -->
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                <h6 class="fw-bold mb-0 text-dark">
                    <i class="bi bi-list-check me-2 text-danger"></i> Audit Log Stream (Page ${currentPage} of ${totalPages})
                </h6>
            </div>
            <div class="card-body p-0">
                <c:choose>
                    <c:when test="${empty logs}">
                        <div class="p-5 text-center text-muted">
                            <i class="bi bi-journal-x fs-1 opacity-50 d-block mb-3"></i>
                            <h6>No activity logs recorded yet.</h6>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-4">Log ID</th>
                                        <th>Timestamp</th>
                                        <th>Actor / User</th>
                                        <th>Action Type</th>
                                        <th class="pe-4">Details &amp; Description</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="l" items="${logs}">
                                        <tr>
                                            <td class="ps-4 text-muted fw-semibold">#${l.id}</td>
                                            <td class="small text-muted">
                                                <i class="bi bi-clock me-1 text-secondary"></i><c:out value="${l.createdAt}" />
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty l.userEmail}">
                                                        <div class="fw-bold small text-dark"><c:out value="${l.userName}" /></div>
                                                        <div class="text-muted small" style="font-size: 0.75rem;"><c:out value="${l.userEmail}" /></div>
                                                    </c:when>
                                                    <c:when test="${not empty l.userId}">
                                                        <span class="text-muted small">User #${l.userId}</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-light text-muted border">System / Anonymous</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${l.action == 'USER_LOGIN'}">
                                                        <span class="badge bg-success-subtle text-success border border-success-subtle">USER_LOGIN</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'USER_LOGOUT'}">
                                                        <span class="badge bg-secondary-subtle text-secondary border">USER_LOGOUT</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'USER_CREATED'}">
                                                        <span class="badge bg-primary-subtle text-primary border border-primary-subtle">USER_CREATED</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'USER_UPDATED'}">
                                                        <span class="badge bg-info-subtle text-info border border-info-subtle">USER_UPDATED</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'USER_DELETED'}">
                                                        <span class="badge bg-danger-subtle text-danger border border-danger-subtle">USER_DELETED</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'EVENT_APPROVED'}">
                                                        <span class="badge bg-success-subtle text-success border border-success-subtle">EVENT_APPROVED</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'EVENT_REJECTED'}">
                                                        <span class="badge bg-danger-subtle text-danger border border-danger-subtle">EVENT_REJECTED</span>
                                                    </c:when>
                                                    <c:when test="${l.action == 'SETTINGS_UPDATED'}">
                                                        <span class="badge bg-warning-subtle text-warning border border-warning-subtle">SETTINGS_UPDATED</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary-subtle text-secondary border"><c:out value="${l.action}" /></span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="pe-4 small text-secondary">
                                                <c:out value="${l.description}" />
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- Pagination Footer -->
            <c:if test="${totalPages > 1}">
                <div class="card-footer bg-white border-0 py-3 d-flex justify-content-between align-items-center">
                    <span class="text-muted small">Showing Page ${currentPage} of ${totalPages} (${totalLogs} total events)</span>
                    <nav aria-label="Activity pagination">
                        <ul class="pagination pagination-sm mb-0">
                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/activity?page=${currentPage - 1}&size=${pageSize}">Previous</a>
                            </li>
                            <c:forEach var="p" begin="1" end="${totalPages}">
                                <c:if test="${p >= currentPage - 2 && p <= currentPage + 2}">
                                    <li class="page-item ${p == currentPage ? 'active' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/activity?page=${p}&size=${pageSize}">${p}</a>
                                    </li>
                                </c:if>
                            </c:forEach>
                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/activity?page=${currentPage + 1}&size=${pageSize}">Next</a>
                            </li>
                        </ul>
                    </nav>
                </div>
            </c:if>
        </div>

    </main>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
