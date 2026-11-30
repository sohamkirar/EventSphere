<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Attendee Portal — EventSphere</title>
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
                <span class="es-eyebrow mb-2"><i class="bi bi-ticket-perforated-fill"></i> Attendee Portal</span>
                <h1 class="es-display fw-bold h2 text-white mb-1">Welcome, <c:out value="${sessionScope.user.name}" /></h1>
                <p class="small mb-0" style="color: var(--es-text-muted);">Manage your confirmed passes, live notifications, and upcoming event registrations.</p>
            </div>
            <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-primary es-btn-sm">
                <i class="bi bi-compass"></i> Explore Public Catalog
            </a>
        </div>

        <!-- 1. Notifications Feed -->
        <section class="es-panel p-4 mb-4" aria-labelledby="notifications-heading">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 id="notifications-heading" class="es-display fw-bold text-white mb-0">
                    <i class="bi bi-bell-fill me-2 text-warning"></i>Notifications &amp; Event Updates
                </h5>
                <span class="es-status es-status--info">${empty notifications ? 0 : notifications.size()} Alert(s)</span>
            </div>

            <c:choose>
                <c:when test="${empty notifications}">
                    <div class="p-3 rounded-3 text-center small" style="background: rgba(255,255,255,0.03); color: var(--es-text-muted);">
                        <i class="bi bi-bell-slash me-1"></i> No active notifications or announcements at this time.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="d-flex flex-column gap-2">
                        <c:forEach var="notif" items="${notifications}">
                            <div class="p-3 rounded-3 d-flex align-items-center gap-3 small" style="background: rgba(139,92,246,0.10); border: 1px solid rgba(139,92,246,0.28);">
                                <i class="bi bi-info-circle-fill fs-5" style="color: #c084fc;"></i>
                                <div class="flex-grow-1 text-white"><c:out value="${notif.message}" /></div>
                                <c:if test="${not empty notif.createdAt}">
                                    <span class="es-mono" style="color: var(--es-text-muted); font-size: 0.75rem;">${notif.createdAt}</span>
                                </c:if>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <!-- 2. Registrations & Profile -->
        <div class="row g-4 mb-4">
            <div class="col-lg-8">
                <div class="es-panel p-4 h-100">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h5 class="es-display fw-bold text-white mb-0">
                            <i class="bi bi-ticket-detailed-fill me-2" style="color: var(--es-magenta);"></i>My Registrations &amp; Passes
                        </h5>
                        <span class="es-status es-status--approved">${registrations.size()} Total</span>
                    </div>

                    <c:choose>
                        <c:when test="${empty registrations}">
                            <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                                <i class="bi bi-ticket-perforated fs-2 d-block mb-2 opacity-50"></i>
                                No event registrations yet. Reserve a pass from the catalog below.
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive es-table-wrap">
                                <table class="table table-hover align-middle mb-0 small">
                                    <thead>
                                        <tr>
                                            <th>Event</th>
                                            <th>Tier</th>
                                            <th>Amount</th>
                                            <th>Transaction ID</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="reg" items="${registrations}">
                                            <tr>
                                                <td class="fw-bold text-white"><c:out value="${reg.eventTitle}" /></td>
                                                <td><c:out value="${reg.ticketType}" /></td>
                                                <td class="es-mono">
                                                    <c:choose>
                                                        <c:when test="${empty reg.amount || reg.amount == 0}">
                                                            <span class="es-status es-status--approved">FREE</span>
                                                        </c:when>
                                                        <c:otherwise>₹${reg.amount}</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td><code class="es-mono" style="color: #d8b4fe;"><c:out value="${reg.transactionId}" /></code></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${reg.status == 'CONFIRMED'}">
                                                            <span class="es-status es-status--approved">CONFIRMED</span>
                                                        </c:when>
                                                        <c:when test="${reg.status == 'CANCELLED'}">
                                                            <span class="es-status es-status--rejected">CANCELLED</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="es-status es-status--info">${reg.status}</span>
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

            <div class="col-lg-4">
                <div class="es-ticket-stub h-100" data-es-tilt>
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <span class="small fw-bold text-uppercase" style="color: #d8b4fe;">Attendee Identity</span>
                        <span class="es-status es-status--approved"><c:out value="${sessionScope.user.status}" /></span>
                    </div>
                    <h4 class="es-display fw-bold text-white mb-1"><c:out value="${sessionScope.user.name}" /></h4>
                    <div class="small mb-2" style="color: var(--es-text-soft);"><c:out value="${sessionScope.user.email}" /></div>
                    <div class="es-ticket-divider"></div>
                    <div class="d-flex justify-content-between align-items-center small">
                        <span style="color: var(--es-text-muted);">Role</span>
                        <span class="es-mono fw-bold text-white">ATTENDEE</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- 3. Upcoming Events Catalog -->
        <section class="es-panel p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
                <div>
                    <h5 class="es-display fw-bold text-white mb-1">
                        <i class="bi bi-compass-fill me-2" style="color: #c084fc;"></i>Upcoming Events (Open for Registration)
                    </h5>
                    <p class="small mb-0" style="color: var(--es-text-muted);">Live synchronization with administrator approvals and ticket quotas.</p>
                </div>
                <span class="es-status es-status--info">${upcomingEvents.size()} Events</span>
            </div>

            <c:choose>
                <c:when test="${empty upcomingEvents}">
                    <div class="p-4 text-center small" style="color: var(--es-text-muted);">
                        No upcoming events found. Check back later once new events are approved.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="row g-4">
                        <c:forEach var="item" items="${upcomingEvents}">
                            <div class="col-md-6">
                                <div class="es-event-card p-4 justify-content-between">
                                    <div>
                                        <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                            <h5 class="es-display fw-bold text-white mb-0"><c:out value="${item.event.title}" /></h5>
                                            <c:choose>
                                                <c:when test="${item.registered}">
                                                    <span class="es-status es-status--info">Registered</span>
                                                </c:when>
                                                <c:when test="${item.openForRegistration}">
                                                    <span class="es-status es-status--approved">Open</span>
                                                </c:when>
                                                <c:when test="${item.soldOut}">
                                                    <span class="es-status es-status--rejected">Sold Out</span>
                                                </c:when>
                                                <c:when test="${item.underReview}">
                                                    <span class="es-status es-status--pending">Under Review</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="es-status es-status--info">${item.event.status}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <p class="small mb-3" style="color: var(--es-text-muted);"><c:out value="${item.event.description}" /></p>
                                        <div class="small mb-3" style="color: var(--es-text-soft);">
                                            <div><i class="bi bi-calendar3 me-2" style="color: #c084fc;"></i><c:out value="${item.event.date}" /><c:if test="${not empty item.event.time}"> at <c:out value="${item.event.time}" /></c:if></div>
                                            <div><i class="bi bi-geo-alt-fill me-2" style="color: #c084fc;"></i><c:out value="${item.event.venue}" /></div>
                                            <c:if test="${item.openForRegistration}">
                                                <div class="mt-1" style="color: #6ee7b7;"><i class="bi bi-ticket-fill me-2"></i><b>${item.totalAvailableTickets}</b> tickets available</div>
                                            </c:if>
                                        </div>
                                    </div>

                                    <div class="pt-3 border-top" style="border-color: rgba(255,255,255,0.08) !important;">
                                        <c:choose>
                                            <c:when test="${item.registered}">
                                                <button class="es-btn es-btn-glass es-btn-sm w-100" disabled>
                                                    <i class="bi bi-check-circle-fill"></i> Registered
                                                </button>
                                            </c:when>
                                            <c:when test="${item.openForRegistration}">
                                                <button type="button" class="es-btn es-btn-primary es-btn-sm w-100"
                                                        data-bs-toggle="modal" data-bs-target="#registerModal${item.event.id}">
                                                    <i class="bi bi-ticket-perforated-fill"></i> Register Now
                                                </button>
                                            </c:when>
                                            <c:when test="${item.soldOut}">
                                                <button class="es-btn es-btn-glass es-btn-sm w-100" disabled>Sold Out</button>
                                            </c:when>
                                            <c:when test="${item.underReview}">
                                                <button class="es-btn es-btn-glass es-btn-sm w-100" disabled>Opening Soon</button>
                                            </c:when>
                                            <c:otherwise>
                                                <button class="es-btn es-btn-glass es-btn-sm w-100" disabled>Unavailable</button>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>

                            <!-- Registration Modal -->
                            <c:if test="${item.openForRegistration}">
                                <div class="modal fade" id="registerModal${item.event.id}" tabindex="-1" aria-labelledby="regModalLabel${item.event.id}" aria-hidden="true">
                                    <div class="modal-dialog modal-dialog-centered">
                                        <div class="modal-content">
                                            <form action="${pageContext.request.contextPath}/attendee/dashboard" method="post">
                                                <input type="hidden" name="action" value="register">
                                                <input type="hidden" name="eventId" value="${item.event.id}">
                                                <input type="hidden" name="eventTitle" value="<c:out value='${item.event.title}' />">

                                                <div class="modal-header">
                                                    <h5 class="modal-title es-display fw-bold text-white" id="regModalLabel${item.event.id}">
                                                        Register for <c:out value="${item.event.title}" />
                                                    </h5>
                                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                </div>

                                                <div class="modal-body">
                                                    <div class="mb-3 small" style="color: var(--es-text-soft);">
                                                        <i class="bi bi-calendar-event me-1"></i> <c:out value="${item.event.date}" /> &bull; <c:out value="${item.event.venue}" />
                                                    </div>

                                                    <label class="form-label small fw-semibold text-white">Select Ticket Tier <span class="text-danger">*</span></label>
                                                    <div class="d-flex flex-column gap-2 mb-3">
                                                        <c:forEach var="tk" items="${item.tickets}" varStatus="status">
                                                            <c:if test="${tk.availableQuantity > 0}">
                                                                <label class="p-3 rounded-3 d-flex justify-content-between align-items-center" style="background: rgba(255,255,255,0.04); border: 1px solid var(--es-border); cursor: pointer;">
                                                                    <div class="d-flex align-items-center gap-2">
                                                                        <input class="form-check-input mt-0" type="radio" name="ticketId" id="tk_${tk.id}" value="${tk.id}" ${status.first ? 'checked' : ''}>
                                                                        <div>
                                                                            <div class="fw-bold text-white"><c:out value="${tk.ticketType}" /></div>
                                                                            <small style="color: var(--es-text-muted);">${tk.availableQuantity} of ${tk.quantity} available</small>
                                                                        </div>
                                                                    </div>
                                                                    <span class="es-mono fw-bold text-white">
                                                                        <c:choose>
                                                                            <c:when test="${tk.price == 0}">FREE</c:when>
                                                                            <c:otherwise>₹${tk.price}</c:otherwise>
                                                                        </c:choose>
                                                                    </span>
                                                                </label>
                                                            </c:if>
                                                        </c:forEach>
                                                    </div>

                                                    <div class="p-3 rounded-3 small" style="background: rgba(139,92,246,0.10); border: 1px solid rgba(139,92,246,0.28); color: var(--es-text-soft);">
                                                        <i class="bi bi-shield-check me-1" style="color: #c084fc;"></i>
                                                        Your pass will be confirmed under <b><c:out value="${sessionScope.user.email}" /></b>.
                                                    </div>
                                                </div>

                                                <div class="modal-footer">
                                                    <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                                                    <button type="submit" class="es-btn es-btn-primary es-btn-sm">
                                                        <i class="bi bi-check-circle"></i> Confirm Registration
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
        </section>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
