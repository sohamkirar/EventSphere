<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Organizer Dashboard - EventSphere</title>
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
            <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/organizer/dashboard">
                <i class="bi bi-megaphone-fill text-primary"></i>
                <span>Event<b>Sphere</b> <small class="badge bg-primary-subtle text-primary ms-1 fs-6">Organizer</small></span>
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

    <!-- Main Dashboard Container -->
    <main class="container py-4 mb-5">

        <!-- Flash Alerts -->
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
                <h3 class="fw-bold mb-1">Event Organizer Studio</h3>
                <p class="text-muted small mb-0">Production, venue coordination, ticket quotas, and attendee relations.</p>
            </div>
            <div class="d-flex align-items-center gap-2">
                <a href="${pageContext.request.contextPath}/organizer/events?action=create" class="btn btn-primary px-3 py-2 shadow-sm fw-semibold">
                    <i class="bi bi-calendar-plus-fill me-2"></i> Create New Event
                </a>
            </div>
        </div>

        <!-- 1. Event Statistics Overview -->
        <section class="mb-4">
            <h5 class="fw-bold text-dark mb-3"><i class="bi bi-bar-chart-line-fill me-2 text-primary"></i>Event Statistics &amp; Metrics</h5>
            <div class="row g-3">
                <div class="col-sm-6 col-lg-3">
                    <div class="card border-0 shadow-sm rounded-3 p-3 bg-white h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="text-muted small fw-semibold text-uppercase">Created Events</div>
                                <div class="fs-4 fw-bold text-dark mt-1">${summary.totalEvents}</div>
                                <div class="text-muted small">In production studio</div>
                            </div>
                            <div class="p-2 bg-primary bg-opacity-10 text-primary rounded-3">
                                <i class="bi bi-calendar3 fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-6 col-lg-3">
                    <div class="card border-0 shadow-sm rounded-3 p-3 bg-white h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="text-muted small fw-semibold text-uppercase">Confirmed Attendees</div>
                                <div class="fs-4 fw-bold text-success mt-1">${summary.confirmedAttendees}</div>
                                <div class="text-muted small">Across all events</div>
                            </div>
                            <div class="p-2 bg-success bg-opacity-10 text-success rounded-3">
                                <i class="bi bi-person-badge-fill fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-6 col-lg-3">
                    <div class="card border-0 shadow-sm rounded-3 p-3 bg-white h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="text-muted small fw-semibold text-uppercase">Tickets Sold</div>
                                <div class="fs-4 fw-bold text-info mt-1">${summary.ticketsSold}</div>
                                <div class="text-muted small">Claimed allocations</div>
                            </div>
                            <div class="p-2 bg-info bg-opacity-10 text-info rounded-3">
                                <i class="bi bi-ticket-detailed-fill fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-sm-6 col-lg-3">
                    <div class="card border-0 shadow-sm rounded-3 p-3 bg-white h-100">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <div class="text-muted small fw-semibold text-uppercase">Gross Sales</div>
                                <div class="fs-4 fw-bold text-dark mt-1">₹${summary.grossSales}</div>
                                <div class="text-muted small">Confirmed volume</div>
                            </div>
                            <div class="p-2 bg-warning bg-opacity-10 text-warning rounded-3">
                                <i class="bi bi-cash-stack fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Main Workspace Grid -->
        <div class="row g-4">
            <!-- 2. Event Management & Upcoming Events -->
            <div class="col-lg-7">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <div>
                            <h6 class="fw-bold mb-0 text-dark">
                                <i class="bi bi-calendar-event-fill me-2 text-primary"></i>Event Management &amp; Upcoming Events
                            </h6>
                            <small class="text-muted">Click any title or Manage button to open event details &amp; ticket tiers.</small>
                        </div>
                        <div class="d-flex align-items-center gap-2">
                            <span class="badge bg-primary-subtle text-primary">${events.size()} Events</span>
                            <a href="${pageContext.request.contextPath}/organizer/events?action=create" class="btn btn-sm btn-outline-primary fw-semibold">
                                <i class="bi bi-plus-lg me-1"></i> New Event
                            </a>
                        </div>
                    </div>
                    <div class="card-body pt-0">
                        <c:choose>
                            <c:when test="${empty events}">
                                <div class="p-4 text-center text-muted">
                                    <i class="bi bi-calendar-plus fs-1 opacity-50 d-block mb-2 text-primary"></i>
                                    <h6>No events created yet.</h6>
                                    <p class="small mb-3">Launch your first event submission to start configuring tickets and venues.</p>
                                    <a href="${pageContext.request.contextPath}/organizer/events?action=create" class="btn btn-primary btn-sm px-3 shadow-sm">
                                        <i class="bi bi-plus-circle-fill me-1"></i> Create First Event
                                    </a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0 small">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Title</th>
                                                <th>Date &amp; Time</th>
                                                <th>Venue</th>
                                                <th>Status</th>
                                                <th class="text-end pe-3">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="ev" items="${events}">
                                                <tr style="cursor: pointer;" onclick="if (!event.target.closest('a, button, input')) window.location.href='${pageContext.request.contextPath}/organizer/events?id=${ev.id}';">
                                                    <td>
                                                        <a href="${pageContext.request.contextPath}/organizer/events?id=${ev.id}"
                                                           class="fw-bold text-primary text-decoration-none d-inline-flex align-items-center gap-1"
                                                           style="font-size: 0.95rem;">
                                                            <span><c:out value="${ev.title}" /></span>
                                                            <i class="bi bi-box-arrow-up-right small text-primary ms-1" style="font-size: 0.75rem;"></i>
                                                        </a>
                                                    </td>
                                                    <td class="text-muted">
                                                        <c:out value="${ev.date}" />
                                                        <c:if test="${not empty ev.time}">
                                                            <small class="text-secondary">&bull; <c:out value="${ev.time}" /></small>
                                                        </c:if>
                                                    </td>
                                                    <td class="text-muted"><c:out value="${ev.venue}" /></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${ev.status == 'APPROVED'}">
                                                                <span class="badge badge-status badge-approved">APPROVED</span>
                                                            </c:when>
                                                            <c:when test="${ev.status == 'PENDING'}">
                                                                <span class="badge badge-status badge-pending">PENDING</span>
                                                            </c:when>
                                                            <c:when test="${ev.status == 'REJECTED'}">
                                                                <span class="badge badge-status badge-rejected">REJECTED</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary-subtle text-secondary">${ev.status}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td class="text-end pe-3">
                                                        <a href="${pageContext.request.contextPath}/organizer/events?id=${ev.id}"
                                                           class="btn btn-sm btn-primary py-1 px-3 shadow-sm fw-semibold"
                                                           title="Manage Event">
                                                            <i class="bi bi-gear-fill me-1"></i> Manage Event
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
            </div>

            <!-- 3. Ticket Management Overview -->
            <div class="col-lg-5">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark">
                            <i class="bi bi-tags-fill me-2 text-success"></i>Ticket Quota &amp; Pricing Management
                        </h6>
                        <span class="badge bg-success-subtle text-success">${tickets.size()} Tiers</span>
                    </div>
                    <div class="card-body pt-0">
                        <c:choose>
                            <c:when test="${empty tickets}">
                                <div class="p-4 text-center text-muted small">
                                    <i class="bi bi-ticket-perforated fs-2 opacity-50 d-block mb-2"></i>
                                    <span>No ticket tiers configured. Select an event to configure pricing and quotas.</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-sm table-hover align-middle mb-0 small">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Tier</th>
                                                <th>Price</th>
                                                <th>Available / Total</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="tk" items="${tickets}">
                                                <tr>
                                                    <td class="fw-semibold text-dark"><c:out value="${tk.ticketType}" /></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${tk.price == 0}">
                                                                <span class="badge bg-success-subtle text-success">Free</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                ₹${tk.price}
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td>
                                                        <span class="fw-semibold text-primary">${tk.availableQuantity}</span> / ${tk.quantity}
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

            <!-- 4. Attendee Communication -->
            <div class="col-12">
                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark">
                            <i class="bi bi-chat-dots-fill me-2 text-info"></i>Attendee Communication Channel
                        </h6>
                        <span class="text-muted small">Registered Attendees Broadcast</span>
                    </div>
                    <div class="card-body pt-0 small">
                        <p class="text-muted mb-3">Send event updates, room change announcements, or scheduling notifications directly to confirmed ticket holders.</p>
                        <div class="d-flex align-items-center justify-content-between p-3 bg-light rounded-3">
                            <div class="d-flex align-items-center gap-3">
                                <i class="bi bi-broadcast fs-3 text-primary"></i>
                                <div>
                                    <div class="fw-semibold">Broadcast Channel Status</div>
                                    <div class="text-muted">${summary.confirmedAttendees} registered attendee(s) ready to receive announcements.</div>
                                </div>
                            </div>
                            <span class="badge bg-light text-muted border">Active Channel</span>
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
