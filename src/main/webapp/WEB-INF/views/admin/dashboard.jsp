<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTab" value="dashboard" />
<c:set var="adminPageTitle" value="Platform Governance" />
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Administrator Dashboard — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <%@ include file="/WEB-INF/views/fragments/admin-nav.jspf" %>

        <!-- KPI Row -->
        <section class="row g-3 mb-4">
            <div class="col-sm-6 col-lg-3">
                <a href="${pageContext.request.contextPath}/admin/users" class="text-decoration-none">
                    <div class="es-panel p-4 h-100">
                        <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Total Users</div>
                        <div class="es-display fw-bold fs-2 text-white mt-1">${stats.totalUsers}</div>
                        <div class="small" style="color: #c084fc;">${stats.totalOrganizers} Organizers &bull; ${stats.totalAttendees} Attendees</div>
                    </div>
                </a>
            </div>
            <div class="col-sm-6 col-lg-3">
                <a href="${pageContext.request.contextPath}/admin/events?filter=PENDING" class="text-decoration-none">
                    <div class="es-panel p-4 h-100">
                        <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Pending Approvals</div>
                        <div class="es-display fw-bold fs-2 mt-1" style="color: #fcd34d;">${pendingEvents.size()}</div>
                        <div class="small" style="color: var(--es-text-muted);">${stats.approvedEvents} Approved Live</div>
                    </div>
                </a>
            </div>
            <div class="col-sm-6 col-lg-3">
                <a href="${pageContext.request.contextPath}/admin/statistics" class="text-decoration-none">
                    <div class="es-panel p-4 h-100">
                        <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Tickets Claimed</div>
                        <div class="es-display fw-bold fs-2 text-white mt-1">${stats.totalTicketsSold}</div>
                        <div class="small" style="color: var(--es-text-muted);">${stats.totalRegistrations} Registrations</div>
                    </div>
                </a>
            </div>
            <div class="col-sm-6 col-lg-3">
                <a href="${pageContext.request.contextPath}/admin/statistics" class="text-decoration-none">
                    <div class="es-panel p-4 h-100">
                        <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Platform Revenue</div>
                        <div class="es-display fw-bold fs-2 es-text-accent mt-1">₹${stats.totalRevenue}</div>
                        <div class="small" style="color: var(--es-text-muted);">Completed transactions</div>
                    </div>
                </a>
            </div>
        </section>

        <!-- Pending Event Queue & Recent Audit Logs -->
        <div class="row g-4">
            <div class="col-lg-7">
                <div class="es-panel p-4 h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="es-display fw-bold text-white mb-0">
                            <i class="bi bi-hourglass-split me-2 text-warning"></i>Pending Approval Queue
                        </h5>
                        <a href="${pageContext.request.contextPath}/admin/events?filter=PENDING" class="es-btn es-btn-glass es-btn-sm">
                            Open Queue
                        </a>
                    </div>
                    <c:choose>
                        <c:when test="${empty pendingEvents}">
                            <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                                All submitted events have been reviewed.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive es-table-wrap">
                                <table class="table table-hover align-middle mb-0 small">
                                    <thead>
                                        <tr>
                                            <th>Event</th>
                                            <th>Date</th>
                                            <th>Venue</th>
                                            <th class="text-end">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="ev" items="${pendingEvents}">
                                            <tr>
                                                <td class="fw-bold text-white"><c:out value="${ev.title}" /></td>
                                                <td class="es-mono">${ev.date}</td>
                                                <td><c:out value="${ev.venue}" /></td>
                                                <td class="text-end">
                                                    <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                        <input type="hidden" name="eventId" value="${ev.id}">
                                                        <input type="hidden" name="action" value="approve">
                                                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">Approve</button>
                                                    </form>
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

            <div class="col-lg-5">
                <div class="es-panel p-4 h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="es-display fw-bold text-white mb-0">
                            <i class="bi bi-activity me-2" style="color: var(--es-magenta);"></i>Recent Activity
                        </h5>
                        <a href="${pageContext.request.contextPath}/admin/activity" class="es-btn es-btn-glass es-btn-sm">All Logs</a>
                    </div>
                    <c:choose>
                        <c:when test="${empty recentLogs}">
                            <div class="p-4 text-center small" style="color: var(--es-text-muted);">No recent activity logs.</div>
                        </c:when>
                        <c:otherwise>
                            <div class="d-flex flex-column gap-2">
                                <c:forEach var="log" items="${recentLogs}">
                                    <div class="p-3 rounded-3 small" style="background: rgba(255,255,255,0.03); border: 1px solid var(--es-border);">
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <span class="es-status es-status--info"><c:out value="${log.action}" /></span>
                                            <span class="es-mono" style="color: var(--es-text-muted); font-size: 0.72rem;">${log.createdAt}</span>
                                        </div>
                                        <div style="color: var(--es-text-soft);"><c:out value="${log.description}" /></div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
