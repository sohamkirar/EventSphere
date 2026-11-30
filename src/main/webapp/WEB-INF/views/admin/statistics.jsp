<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTab" value="statistics" />
<c:set var="adminPageTitle" value="Platform Analytics & Telemetry" />
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Platform Statistics — EventSphere Admin</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <%@ include file="/WEB-INF/views/fragments/admin-nav.jspf" %>

        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted);">Total Users</div>
                    <div class="es-display fw-bold fs-2 text-white mt-1">${stats.totalUsers}</div>
                    <div class="small" style="color: #c084fc;">Platform accounts</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted);">Pending Reviews</div>
                    <div class="es-display fw-bold fs-2 mt-1" style="color: #fcd34d;">${stats.pendingEvents}</div>
                    <div class="small" style="color: var(--es-text-muted);">Awaiting approval</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted);">Tickets Sold</div>
                    <div class="es-display fw-bold fs-2 text-white mt-1">${stats.totalTicketsSold}</div>
                    <div class="small" style="color: var(--es-text-muted);">${stats.totalRegistrations} registrations</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted);">Total Revenue</div>
                    <div class="es-display fw-bold fs-2 es-text-accent mt-1">₹${stats.totalRevenue}</div>
                    <div class="small" style="color: var(--es-text-muted);">Completed payments</div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-md-6">
                <div class="es-panel p-4 h-100">
                    <h5 class="es-display fw-bold text-white mb-3">Event Lifecycle Breakdown</h5>
                    <div class="d-flex flex-column gap-3 small">
                        <div class="d-flex justify-content-between"><span>Total Events</span><strong class="es-mono text-white">${stats.totalEvents}</strong></div>
                        <div class="d-flex justify-content-between"><span>Approved &amp; Live</span><strong class="es-mono" style="color: #6ee7b7;">${stats.approvedEvents}</strong></div>
                        <div class="d-flex justify-content-between"><span>Pending Review</span><strong class="es-mono" style="color: #fcd34d;">${stats.pendingEvents}</strong></div>
                        <div class="d-flex justify-content-between"><span>Rejected</span><strong class="es-mono" style="color: #fca5a5;">${stats.rejectedEvents}</strong></div>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="es-panel p-4 h-100">
                    <h5 class="es-display fw-bold text-white mb-3">User Role Distribution</h5>
                    <div class="d-flex flex-column gap-3 small">
                        <div class="d-flex justify-content-between"><span>Event Organizers</span><strong class="es-mono text-white">${stats.totalOrganizers}</strong></div>
                        <div class="d-flex justify-content-between"><span>Attendees</span><strong class="es-mono text-white">${stats.totalAttendees}</strong></div>
                        <div class="d-flex justify-content-between"><span>Confirmed Registrations</span><strong class="es-mono" style="color: #c084fc;">${stats.totalRegistrations}</strong></div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
