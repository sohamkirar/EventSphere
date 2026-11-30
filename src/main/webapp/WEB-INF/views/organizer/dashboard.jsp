<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Organizer Studio — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <!-- Flash Alerts -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show border-0 mb-4" style="background: rgba(16,185,129,0.16); color: #a7f3d0;" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i><c:out value="${sessionScope.successMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("successMessage"); %>
        </c:if>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show border-0 mb-4" style="background: rgba(239,68,68,0.16); color: #fecaca;" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${sessionScope.errorMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("errorMessage"); %>
        </c:if>

        <!-- Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4 pb-3 border-bottom" style="border-color: var(--es-border) !important;">
            <div>
                <span class="es-eyebrow mb-2"><i class="bi bi-megaphone-fill"></i> Organizer Studio</span>
                <h1 class="es-display fw-bold h2 text-white mb-1">Production &amp; Event Studio</h1>
                <p class="small mb-0" style="color: var(--es-text-muted);">Manage your events, ticket tiers, quotas, and confirmed attendee rosters.</p>
            </div>
            <a href="${pageContext.request.contextPath}/organizer/events?action=create" class="es-btn es-btn-primary">
                <i class="bi bi-calendar-plus-fill"></i> Create New Event
            </a>
        </div>

        <!-- 1. KPI Cards -->
        <section class="row g-3 mb-4">
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Created Events</div>
                    <div class="es-display fw-bold fs-2 text-white mt-1">${summary.totalEvents}</div>
                    <div class="small" style="color: #c084fc;">In production studio</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Confirmed Attendees</div>
                    <div class="es-display fw-bold fs-2 mt-1" style="color: #6ee7b7;">${summary.confirmedAttendees}</div>
                    <div class="small" style="color: var(--es-text-muted);">Across all events</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Tickets Sold</div>
                    <div class="es-display fw-bold fs-2 text-white mt-1">${summary.ticketsSold}</div>
                    <div class="small" style="color: var(--es-text-muted);">Claimed allocations</div>
                </div>
            </div>
            <div class="col-sm-6 col-lg-3">
                <div class="es-panel p-4 h-100">
                    <div class="small text-uppercase fw-bold" style="color: var(--es-text-muted); letter-spacing: 0.08em;">Gross Sales</div>
                    <div class="es-display fw-bold fs-2 es-text-accent mt-1">₹${summary.grossSales}</div>
                    <div class="small" style="color: var(--es-text-muted);">Confirmed volume</div>
                </div>
            </div>
        </section>

        <!-- 2. Events & Ticket Tiers -->
        <div class="row g-4">
            <div class="col-lg-7">
                <div class="es-panel p-4 h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="es-display fw-bold text-white mb-0">
                            <i class="bi bi-calendar-event-fill me-2" style="color: #c084fc;"></i>Your Events
                        </h5>
                        <span class="es-status es-status--info">${events.size()} Events</span>
                    </div>

                    <c:choose>
                        <c:when test="${empty events}">
                            <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                                <i class="bi bi-calendar-plus fs-2 d-block mb-2" style="color: #c084fc;"></i>
                                <p class="mb-3">No events created yet. Launch your first event submission.</p>
                                <a href="${pageContext.request.contextPath}/organizer/events?action=create" class="es-btn es-btn-primary es-btn-sm">
                                    Create First Event
                                </a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive es-table-wrap">
                                <table class="table table-hover align-middle mb-0 small">
                                    <thead>
                                        <tr>
                                            <th>Title</th>
                                            <th>Date &amp; Time</th>
                                            <th>Venue</th>
                                            <th>Status</th>
                                            <th class="text-end">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="ev" items="${events}">
                                            <tr style="cursor: pointer;" onclick="if (!event.target.closest('a, button, input')) window.location.href='${pageContext.request.contextPath}/organizer/events?id=${ev.id}';">
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/organizer/events?id=${ev.id}" class="fw-bold text-white text-decoration-none">
                                                        <c:out value="${ev.title}" />
                                                    </a>
                                                </td>
                                                <td><c:out value="${ev.date}" /> <c:if test="${not empty ev.time}">&bull; ${ev.time}</c:if></td>
                                                <td><c:out value="${ev.venue}" /></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${ev.status == 'APPROVED'}"><span class="es-status es-status--approved">APPROVED</span></c:when>
                                                        <c:when test="${ev.status == 'PENDING'}"><span class="es-status es-status--pending">PENDING</span></c:when>
                                                        <c:when test="${ev.status == 'REJECTED'}"><span class="es-status es-status--rejected">REJECTED</span></c:when>
                                                        <c:otherwise><span class="es-status es-status--info">${ev.status}</span></c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-end">
                                                    <a href="${pageContext.request.contextPath}/organizer/events?id=${ev.id}" class="es-btn es-btn-primary es-btn-sm">
                                                        Manage
                                                    </a>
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
                            <i class="bi bi-tags-fill me-2" style="color: var(--es-magenta);"></i>Ticket Allocations
                        </h5>
                        <span class="es-status es-status--approved">${tickets.size()} Tiers</span>
                    </div>

                    <c:choose>
                        <c:when test="${empty tickets}">
                            <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                                No ticket tiers configured yet. Open an event to add tiers.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive es-table-wrap">
                                <table class="table table-sm table-hover align-middle mb-0 small">
                                    <thead>
                                        <tr>
                                            <th>Tier</th>
                                            <th>Price</th>
                                            <th>Remaining</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="tk" items="${tickets}">
                                            <tr>
                                                <td class="fw-bold text-white"><c:out value="${tk.ticketType}" /></td>
                                                <td class="es-mono">
                                                    <c:choose>
                                                        <c:when test="${tk.price == 0}"><span class="es-status es-status--approved">FREE</span></c:when>
                                                        <c:otherwise>₹${tk.price}</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="es-mono"><span style="color: #c084fc;">${tk.availableQuantity}</span> / ${tk.quantity}</td>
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
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
