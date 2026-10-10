<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Attendee Portal - EventSphere</title>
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
            <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/attendee/dashboard">
                <i class="bi bi-ticket-perforated-fill text-info"></i>
                <span>Event<b>Sphere</b> <small class="badge bg-info-subtle text-info ms-1 fs-6">Attendee</small></span>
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
                <h3 class="fw-bold mb-1">My Attendee Portal</h3>
                <p class="text-muted small mb-0">Browse approved events, review your reservations, and manage profile credentials.</p>
            </div>
            <div class="text-secondary small">
                <i class="bi bi-person-check-fill text-info me-1"></i> Active Role: <b>ATTENDEE</b>
            </div>
        </div>

        <!-- 1. Event Updates (Notification Feed) -->
        <section class="mb-4">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                    <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-bell-fill me-2 text-warning"></i>Event Updates &amp; Alerts</h6>
                    <c:choose>
                        <c:when test="${not empty notifications}">
                            <span class="badge bg-warning-subtle text-warning">${notifications.size()} Alert(s)</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-secondary-subtle text-secondary">0 Alerts</span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="card-body pt-0">
                    <c:choose>
                        <c:when test="${empty notifications}">
                            <div class="p-3 text-center text-muted small">
                                <i class="bi bi-bell-slash text-muted opacity-50 me-1"></i>
                                No active notifications or announcements at this time.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="d-flex flex-column gap-2">
                                <c:forEach var="notif" items="${notifications}">
                                    <div class="alert alert-info py-2 px-3 small mb-0 d-flex align-items-center">
                                        <i class="bi bi-info-circle-fill me-2 fs-5 text-primary"></i>
                                        <div class="flex-grow-1">
                                            <c:out value="${notif.message}" />
                                        </div>
                                        <c:if test="${not empty notif.createdAt}">
                                            <small class="text-muted ms-2">${notif.createdAt}</small>
                                        </c:if>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </section>

        <!-- Main Workspace Grid -->
        <div class="row g-4">
            <!-- 2. Registration History & Ticket Purchases -->
            <div class="col-lg-7">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-ticket-detailed-fill me-2 text-primary"></i>Registration History &amp; Ticket Purchases</h6>
                        <span class="badge bg-success-subtle text-success">${registrations.size()} Confirmed</span>
                    </div>
                    <div class="card-body pt-0">
                        <c:choose>
                            <c:when test="${empty registrations}">
                                <div class="p-4 text-center text-muted small">
                                    <i class="bi bi-ticket-perforated fs-2 opacity-50 d-block mb-2"></i>
                                    <h6>No event registrations yet.</h6>
                                    <p class="mb-0">Browse the catalog below to reserve passes for approved events.</p>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0 small">
                                        <thead class="table-light">
                                            <tr>
                                                <th>Event</th>
                                                <th>Ticket Tier</th>
                                                <th>Amount</th>
                                                <th>Transaction ID</th>
                                                <th>Status</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="reg" items="${registrations}">
                                                <tr>
                                                    <td class="fw-semibold text-dark"><c:out value="${reg.eventTitle}" /></td>
                                                    <td><c:out value="${reg.ticketType}" /></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${empty reg.amount || reg.amount == 0}">
                                                                <span class="badge bg-success-subtle text-success">Free</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                ₹${reg.amount}
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td><code><c:out value="${reg.transactionId}" /></code></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${reg.status == 'CONFIRMED'}">
                                                                <span class="badge badge-status badge-approved">CONFIRMED</span>
                                                            </c:when>
                                                            <c:when test="${reg.status == 'CANCELLED'}">
                                                                <span class="badge badge-status badge-rejected">CANCELLED</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary-subtle text-secondary">${reg.status}</span>
                                                            </c:otherwise>
                                                        </c:choose>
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

            <!-- 3. Profile Management -->
            <div class="col-lg-5">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-person-circle me-2 text-secondary"></i>Profile Management</h6>
                    </div>
                    <div class="card-body pt-0 small">
                        <div class="mb-3">
                            <label class="text-muted fw-semibold d-block">Full Name</label>
                            <span class="text-dark fw-bold fs-6"><c:out value="${sessionScope.user.name}" /></span>
                        </div>
                        <div class="mb-3">
                            <label class="text-muted fw-semibold d-block">Email Address</label>
                            <span class="text-dark"><c:out value="${sessionScope.user.email}" /></span>
                        </div>
                        <div class="mb-3">
                            <label class="text-muted fw-semibold d-block">Account Status</label>
                            <span class="badge bg-success-subtle text-success"><c:out value="${sessionScope.user.status}" /></span>
                        </div>
                        <button class="btn btn-sm btn-outline-secondary w-100" disabled>Edit Profile Details</button>
                    </div>
                </div>
            </div>

            <!-- 4. Upcoming Events Catalog (Live Persisted Status Synchronization) -->
            <div class="col-12">
                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                        <div>
                            <h6 class="fw-bold mb-0 text-dark">
                                <i class="bi bi-compass-fill me-2 text-primary"></i>Upcoming Events (Open for Registration)
                            </h6>
                            <small class="text-muted">Live synchronization with administrator approvals and ticket quotas.</small>
                        </div>
                        <span class="badge bg-primary-subtle text-primary">${upcomingEvents.size()} Events</span>
                    </div>
                    <div class="card-body pt-0">
                        <c:choose>
                            <c:when test="${empty upcomingEvents}">
                                <div class="p-4 text-center text-muted">
                                    <i class="bi bi-calendar-x fs-1 opacity-50 d-block mb-2"></i>
                                    <h6>No upcoming events found.</h6>
                                    <p class="small mb-0">Check back later once new event submissions are published.</p>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="row g-3">
                                    <c:forEach var="item" items="${upcomingEvents}">
                                        <div class="col-md-6">
                                            <div class="border rounded-3 p-3 bg-light h-100 d-flex flex-column justify-content-between">
                                                <div>
                                                    <div class="d-flex justify-content-between align-items-start mb-2">
                                                        <h6 class="fw-bold mb-0 text-dark">
                                                            <c:out value="${item.event.title}" />
                                                        </h6>
                                                        <c:choose>
                                                            <c:when test="${item.registered}">
                                                                <span class="badge bg-primary">Registered</span>
                                                            </c:when>
                                                            <c:when test="${item.openForRegistration}">
                                                                <span class="badge bg-success">Open</span>
                                                            </c:when>
                                                            <c:when test="${item.soldOut}">
                                                                <span class="badge bg-danger">Sold Out</span>
                                                            </c:when>
                                                            <c:when test="${item.underReview}">
                                                                <span class="badge bg-warning text-dark">Under Review</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary">${item.event.status}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <p class="text-muted small mb-2"><c:out value="${item.event.description}" /></p>
                                                    <div class="small text-secondary mb-3">
                                                        <div><i class="bi bi-calendar3 me-1"></i> <c:out value="${item.event.date}" /><c:if test="${not empty item.event.time}"> at <c:out value="${item.event.time}" /></c:if></div>
                                                        <div><i class="bi bi-geo-alt-fill me-1"></i> <c:out value="${item.event.venue}" /></div>
                                                        <c:if test="${item.openForRegistration}">
                                                            <div class="text-success mt-1">
                                                                <i class="bi bi-ticket-fill me-1"></i> <b>${item.totalAvailableTickets}</b> tickets available
                                                            </div>
                                                        </c:if>
                                                    </div>
                                                </div>

                                                <!-- Action Controls -->
                                                <div class="pt-2 border-top">
                                                    <c:choose>
                                                        <c:when test="${item.registered}">
                                                            <button class="btn btn-sm btn-primary w-100" disabled>
                                                                <i class="bi bi-check-circle-fill me-1"></i> Registered
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${item.openForRegistration}">
                                                            <button type="button" class="btn btn-sm btn-success fw-semibold shadow-sm w-100"
                                                                    data-bs-toggle="modal" data-bs-target="#registerModal${item.event.id}">
                                                                <i class="bi bi-ticket-perforated-fill me-1"></i> Register Now
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${item.soldOut}">
                                                            <button class="btn btn-sm btn-secondary w-100" disabled>
                                                                <i class="bi bi-x-circle me-1"></i> Sold Out
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${item.underReview}">
                                                            <button class="btn btn-sm btn-secondary w-100" disabled>
                                                                <i class="bi bi-hourglass-split me-1"></i> Opening Soon
                                                            </button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <button class="btn btn-sm btn-secondary w-100" disabled>
                                                                Unavailable
                                                            </button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Registration Modal for Open Events -->
                                        <c:if test="${item.openForRegistration}">
                                            <div class="modal fade" id="registerModal${item.event.id}" tabindex="-1" aria-labelledby="regModalLabel${item.event.id}" aria-hidden="true">
                                                <div class="modal-dialog">
                                                    <div class="modal-content">
                                                        <form action="${pageContext.request.contextPath}/attendee/dashboard" method="post">
                                                            <input type="hidden" name="action" value="register">
                                                            <input type="hidden" name="eventId" value="${item.event.id}">
                                                            <input type="hidden" name="eventTitle" value="<c:out value='${item.event.title}' />">

                                                            <div class="modal-header">
                                                                <h5 class="modal-title fw-bold" id="regModalLabel${item.event.id}">
                                                                    Register for <c:out value="${item.event.title}" />
                                                                </h5>
                                                                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                            </div>

                                                            <div class="modal-body">
                                                                <div class="mb-3">
                                                                    <div class="small text-muted mb-1"><i class="bi bi-calendar-event me-1"></i> Date &amp; Venue</div>
                                                                    <div class="fw-semibold text-dark"><c:out value="${item.event.date}" /> &bull; <c:out value="${item.event.venue}" /></div>
                                                                </div>

                                                                <label class="form-label small fw-semibold">Select Ticket Tier <span class="text-danger">*</span></label>
                                                                <div class="d-flex flex-column gap-2 mb-3">
                                                                    <c:forEach var="tk" items="${item.tickets}" varStatus="status">
                                                                        <c:if test="${tk.availableQuantity > 0}">
                                                                            <div class="form-check p-3 border rounded">
                                                                                <input class="form-check-input" type="radio" name="ticketId" id="tk_${tk.id}" value="${tk.id}" ${status.first ? 'checked' : ''}>
                                                                                <label class="form-check-label w-100" for="tk_${tk.id}">
                                                                                    <div class="d-flex justify-content-between align-items-center">
                                                                                        <span class="fw-bold"><c:out value="${tk.ticketType}" /></span>
                                                                                        <span class="badge bg-success">
                                                                                            <c:choose>
                                                                                                <c:when test="${tk.price == 0}">FREE</c:when>
                                                                                                <c:otherwise>₹${tk.price}</c:otherwise>
                                                                                            </c:choose>
                                                                                        </span>
                                                                                    </div>
                                                                                    <small class="text-muted">${tk.availableQuantity} of ${tk.quantity} available</small>
                                                                                </label>
                                                                            </div>
                                                                        </c:if>
                                                                    </c:forEach>
                                                                </div>

                                                                <div class="alert alert-light border small text-muted mb-0">
                                                                    <i class="bi bi-shield-check text-primary me-1"></i>
                                                                    By confirming registration, your pass will be reserved and verified under your attendee account (<b><c:out value="${sessionScope.user.email}" /></b>).
                                                                </div>
                                                            </div>

                                                            <div class="modal-footer">
                                                                <button type="button" class="btn btn-light btn-sm" data-bs-dismiss="modal">Cancel</button>
                                                                <button type="submit" class="btn btn-success btn-sm px-4 fw-semibold">
                                                                    <i class="bi bi-check-circle me-1"></i> Confirm Registration
                                                                </button>
                                                            </div>
                                                        </form>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:if>

                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- Bootstrap 5 JavaScript Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
