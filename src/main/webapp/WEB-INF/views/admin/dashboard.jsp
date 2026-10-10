<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Administrator Dashboard - EventSphere</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- EventSphere Custom CSS -->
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
                    <a class="nav-link active bg-primary" href="${pageContext.request.contextPath}/admin/dashboard">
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
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/activity">
                        <i class="bi bi-activity me-1"></i> Activity Logs
                    </a>
                </li>
            </ul>
        </div>
    </div>

    <!-- Main Dashboard Container -->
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

        <!-- Header Banner -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 pb-2 border-bottom">
            <div>
                <h3 class="fw-bold mb-1">Administrator Control Center</h3>
                <p class="text-muted small mb-0">Platform governance, event verification pipelines, telemetry, and system parameters.</p>
            </div>
            <div class="d-flex gap-2">
                <a href="${pageContext.request.contextPath}/admin/events" class="btn btn-outline-warning btn-sm">
                    <i class="bi bi-inbox-fill me-1"></i> Review Queue (${pendingEvents.size()})
                </a>
                <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-outline-primary btn-sm">
                    <i class="bi bi-person-plus-fill me-1"></i> Manage Users
                </a>
            </div>
        </div>

        <!-- 1. Live Platform Statistics Overview -->
        <section class="mb-4">
            <div class="row g-3">
                <div class="col-sm-6 col-lg-3">
                    <a href="${pageContext.request.contextPath}/admin/users" class="text-decoration-none">
                        <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="text-muted small fw-semibold text-uppercase">Total Users</div>
                                    <div class="fs-3 fw-bold text-dark mt-1">${stats.totalUsers}</div>
                                    <div class="text-muted small">${stats.totalOrganizers} Organizers, ${stats.totalAttendees} Attendees</div>
                                </div>
                                <div class="p-3 bg-primary bg-opacity-10 text-primary rounded-4">
                                    <i class="bi bi-people-fill fs-3"></i>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>

                <div class="col-sm-6 col-lg-3">
                    <a href="${pageContext.request.contextPath}/admin/events?filter=PENDING" class="text-decoration-none">
                        <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="text-muted small fw-semibold text-uppercase">Pending Reviews</div>
                                    <div class="fs-3 fw-bold text-warning mt-1">${stats.pendingEvents}</div>
                                    <div class="text-warning small fw-semibold"><i class="bi bi-exclamation-circle me-1"></i>Action required</div>
                                </div>
                                <div class="p-3 bg-warning bg-opacity-10 text-warning rounded-4">
                                    <i class="bi bi-hourglass-split fs-3"></i>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>

                <div class="col-sm-6 col-lg-3">
                    <a href="${pageContext.request.contextPath}/admin/events?filter=APPROVED" class="text-decoration-none">
                        <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="text-muted small fw-semibold text-uppercase">Approved Events</div>
                                    <div class="fs-3 fw-bold text-success mt-1">${stats.approvedEvents}</div>
                                    <div class="text-muted small">Out of ${stats.totalEvents} total submissions</div>
                                </div>
                                <div class="p-3 bg-success bg-opacity-10 text-success rounded-4">
                                    <i class="bi bi-calendar-check-fill fs-3"></i>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>

                <div class="col-sm-6 col-lg-3">
                    <a href="${pageContext.request.contextPath}/admin/statistics" class="text-decoration-none">
                        <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                            <div class="d-flex justify-content-between align-items-center">
                                <div>
                                    <div class="text-muted small fw-semibold text-uppercase">Ticket Revenue</div>
                                    <div class="fs-3 fw-bold text-info mt-1">₹${stats.totalRevenue}</div>
                                    <div class="text-muted small">${stats.totalTicketsSold} tickets sold</div>
                                </div>
                                <div class="p-3 bg-info bg-opacity-10 text-info rounded-4">
                                    <i class="bi bi-currency-rupee fs-3"></i>
                                </div>
                            </div>
                        </div>
                    </a>
                </div>
            </div>
        </section>

        <!-- Main Workspace Grid -->
        <div class="row g-4">

            <!-- 2. Event Approvals Queue -->
            <div class="col-lg-7">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark">
                            <i class="bi bi-clipboard-check-fill me-2 text-warning"></i>Event Approvals Queue
                        </h6>
                        <a href="${pageContext.request.contextPath}/admin/events" class="small text-decoration-none fw-semibold">View All (${pendingEvents.size()}) &rarr;</a>
                    </div>
                    <div class="card-body pt-0">
                        <c:choose>
                            <c:when test="${empty pendingEvents}">
                                <div class="p-4 text-center text-muted">
                                    <i class="bi bi-check2-circle fs-1 text-success opacity-50 d-block mb-2"></i>
                                    <span class="small">The review queue is currently empty. All submissions have been evaluated.</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0 small">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Title</th>
                                                <th>Organizer</th>
                                                <th>Date</th>
                                                <th class="text-end">Verification Action</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="pe" items="${pendingEvents}">
                                                <tr>
                                                    <td>
                                                        <div class="fw-semibold text-dark"><c:out value="${pe.title}" /></div>
                                                        <small class="text-muted"><c:out value="${pe.venue}" /></small>
                                                    </td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${not empty pe.organizerName}">
                                                                <c:out value="${pe.organizerName}" />
                                                            </c:when>
                                                            <c:otherwise>
                                                                Organizer #<c:out value="${pe.organizerId}" />
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-muted"><c:out value="${pe.date}" /></td>
                                                    <td class="text-end">
                                                        <div class="d-inline-flex gap-1">
                                                            <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                                <input type="hidden" name="action" value="approve">
                                                                <input type="hidden" name="eventId" value="${pe.id}">
                                                                <button type="submit" class="btn btn-sm btn-success py-0 px-2" title="Approve">
                                                                    <i class="bi bi-check-lg"></i>
                                                                </button>
                                                            </form>
                                                            <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                                <input type="hidden" name="action" value="reject">
                                                                <input type="hidden" name="eventId" value="${pe.id}">
                                                                <button type="submit" class="btn btn-sm btn-outline-danger py-0 px-2" title="Reject">
                                                                    <i class="bi bi-x-lg"></i>
                                                                </button>
                                                            </form>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- 3. System Activity Monitoring -->
            <div class="col-lg-5">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-activity me-2 text-danger"></i>System Activity Monitoring</h6>
                        <a href="${pageContext.request.contextPath}/admin/activity" class="small text-decoration-none fw-semibold">View All Logs &rarr;</a>
                    </div>
                    <div class="card-body pt-0">
                        <c:choose>
                            <c:when test="${empty recentLogs}">
                                <div class="p-3 text-center text-muted small">No recent logs recorded.</div>
                            </c:when>
                            <c:otherwise>
                                <ul class="list-group list-group-flush small">
                                    <c:forEach var="rl" items="${recentLogs}">
                                        <li class="list-group-item px-0 py-2 d-flex justify-content-between align-items-start">
                                            <div>
                                                <div class="fw-semibold text-dark">
                                                    <c:out value="${rl.action}" />
                                                    <c:if test="${not empty rl.userName}">
                                                        <small class="text-muted fw-normal">&bull; <c:out value="${rl.userName}" /></small>
                                                    </c:if>
                                                </div>
                                                <div class="text-muted" style="font-size: 0.78rem;"><c:out value="${rl.description}" /></div>
                                            </div>
                                            <span class="badge bg-light text-muted border text-nowrap ms-2" style="font-size: 0.7rem;"><c:out value="${rl.createdAt}" /></span>
                                        </li>
                                    </c:forEach>
                                </ul>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- 4. Recent Platform Events -->
            <div class="col-lg-8">
                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-calendar-event-fill me-2 text-primary"></i>Recently Registered Events</h6>
                        <a href="${pageContext.request.contextPath}/admin/events" class="small text-decoration-none fw-semibold">All Events &rarr;</a>
                    </div>
                    <div class="card-body pt-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0 small">
                                <thead class="table-light">
                                    <tr>
                                        <th>Title</th>
                                        <th>Venue</th>
                                        <th>Date &amp; Time</th>
                                        <th>Organizer</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="rev" items="${recentEvents}">
                                        <tr>
                                            <td class="fw-semibold text-dark"><c:out value="${rev.title}" /></td>
                                            <td class="text-muted"><c:out value="${rev.venue}" /></td>
                                            <td class="text-muted"><c:out value="${rev.date}" /><c:if test="${not empty rev.time}"> <small class="text-secondary">&bull; <c:out value="${rev.time}" /></small></c:if></td>
                                            <td class="text-muted">
                                                <c:choose>
                                                    <c:when test="${not empty rev.organizerName}">
                                                        <c:out value="${rev.organizerName}" />
                                                    </c:when>
                                                    <c:otherwise>
                                                        Organizer #<c:out value="${rev.organizerId}" />
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${rev.status == 'APPROVED'}">
                                                        <span class="badge badge-status badge-approved">APPROVED</span>
                                                    </c:when>
                                                    <c:when test="${rev.status == 'PENDING'}">
                                                        <span class="badge badge-status badge-pending">PENDING</span>
                                                    </c:when>
                                                    <c:when test="${rev.status == 'REJECTED'}">
                                                        <span class="badge badge-status badge-rejected">REJECTED</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary-subtle text-secondary">${rev.status}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 5. System Settings Preview -->
            <div class="col-lg-4">
                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-gear-fill me-2 text-secondary"></i>System Settings</h6>
                        <a href="${pageContext.request.contextPath}/admin/settings" class="small text-decoration-none fw-semibold">Edit &rarr;</a>
                    </div>
                    <div class="card-body pt-0 small">
                        <c:forEach var="st" items="${settings}">
                            <div class="d-flex justify-content-between py-2 border-bottom">
                                <span class="text-muted"><c:out value="${st.settingKey}" />:</span>
                                <span class="fw-semibold text-dark"><c:out value="${st.settingValue}" /></span>
                            </div>
                        </c:forEach>
                        <div class="mt-3 text-end">
                            <a href="${pageContext.request.contextPath}/admin/settings" class="btn btn-outline-secondary btn-sm">
                                <i class="bi bi-sliders me-1"></i> Configure Settings
                            </a>
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </main>

    <!-- Bootstrap 5 JavaScript Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
