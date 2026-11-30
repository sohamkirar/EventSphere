<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title><c:out value="${eventDto.event.title}" /> — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <div class="mb-4">
            <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-glass es-btn-sm">
                <i class="bi bi-arrow-left"></i> Back to Events
            </a>
        </div>

        <div class="row g-4 align-items-start">
            <!-- Left: Event Overview & Details -->
            <div class="col-lg-7">
                <div class="es-panel-glass overflow-hidden mb-4">
                    <div class="es-carousel-art--${eventDto.category} p-4 p-md-5">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                            <span class="es-badge-cat">${eventDto.categoryLabel}</span>
                            <span class="es-status es-status--approved">${eventDto.event.status}</span>
                        </div>
                        <h1 class="es-display fw-bold display-5 text-white mb-3">
                            <c:out value="${eventDto.event.title}" />
                        </h1>
                        <div class="d-flex flex-wrap gap-4 small" style="color: var(--es-text-soft);">
                            <span><i class="bi bi-calendar3 me-1 text-white"></i> <c:out value="${eventDto.event.date}" /></span>
                            <span><i class="bi bi-clock me-1 text-white"></i> <c:out value="${eventDto.event.time}" /></span>
                            <span><i class="bi bi-geo-alt-fill me-1 text-white"></i> <c:out value="${eventDto.event.venue}" /></span>
                        </div>
                    </div>

                    <div class="p-4 p-md-5">
                        <c:if test="${not empty eventDto.isoDateTime}">
                            <div class="mb-4 pb-4 border-bottom" style="border-color: rgba(255,255,255,0.08) !important;">
                                <div class="small text-uppercase fw-bold mb-2" style="color: var(--es-text-muted); letter-spacing: 0.1em;">
                                    Starts In
                                </div>
                                <div class="es-countdown-wrap" data-countdown="${eventDto.isoDateTime}">
                                    <div class="es-countdown-box">
                                        <div class="es-countdown-val" data-cd="days">00</div>
                                        <div class="es-countdown-lbl">Days</div>
                                    </div>
                                    <div class="es-countdown-box">
                                        <div class="es-countdown-val" data-cd="hours">00</div>
                                        <div class="es-countdown-lbl">Hours</div>
                                    </div>
                                    <div class="es-countdown-box">
                                        <div class="es-countdown-val" data-cd="minutes">00</div>
                                        <div class="es-countdown-lbl">Minutes</div>
                                    </div>
                                    <div class="es-countdown-box">
                                        <div class="es-countdown-val" data-cd="seconds">00</div>
                                        <div class="es-countdown-lbl">Seconds</div>
                                    </div>
                                </div>
                            </div>
                        </c:if>

                        <h5 class="es-display fw-bold text-white mb-2">About This Event</h5>
                        <p style="color: var(--es-text-soft); line-height: 1.75; white-space: pre-line;">
                            <c:out value="${eventDto.event.description}" />
                        </p>

                        <c:if test="${not empty eventDto.event.organizerName}">
                            <div class="mt-4 pt-3 border-top d-flex align-items-center gap-3" style="border-color: rgba(255,255,255,0.08) !important;">
                                <div class="es-category-icon" style="width: 42px; height: 42px; font-size: 1rem;">
                                    <i class="bi bi-megaphone-fill"></i>
                                </div>
                                <div>
                                    <div class="small" style="color: var(--es-text-muted);">Organized By</div>
                                    <div class="fw-bold text-white"><c:out value="${eventDto.event.organizerName}" /></div>
                                </div>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>

            <!-- Right: Ticket Booking & Digital Pass Preview -->
            <div class="col-lg-5">
                <div class="es-ticket-stub mb-4" data-es-tilt>
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="small fw-bold text-uppercase" style="color: #d8b4fe;">Digital Pass Preview</span>
                        <span class="es-mono small text-white">#ES-${eventDto.event.id}</span>
                    </div>
                    <h4 class="es-display fw-bold text-white mb-1"><c:out value="${eventDto.event.title}" /></h4>
                    <div class="small" style="color: var(--es-text-soft);">
                        <c:out value="${eventDto.event.venue}" /> &bull; <c:out value="${eventDto.event.date}" />
                    </div>
                    <div class="es-ticket-divider"></div>
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="small" style="color: var(--es-text-muted);">Available Passes</span>
                        <span class="es-mono fw-bold text-white">${eventDto.totalAvailable} / ${eventDto.totalCapacity}</span>
                    </div>
                </div>

                <div class="es-panel p-4">
                    <h5 class="es-display fw-bold text-white mb-3">
                        <i class="bi bi-ticket-perforated-fill me-2" style="color: var(--es-magenta);"></i>Select Ticket Tier
                    </h5>

                    <c:choose>
                        <c:when test="${alreadyRegistered}">
                            <div class="alert alert-success border-0 mb-3" style="background: rgba(16,185,129,0.16); color: #a7f3d0;">
                                <i class="bi bi-check-circle-fill me-2"></i>
                                You are already registered for this event!
                                <c:if test="${not empty existingRegistration.transactionId}">
                                    <div class="small mt-1 es-mono">Pass ID: <c:out value="${existingRegistration.transactionId}" /></div>
                                </c:if>
                            </div>
                            <a href="${pageContext.request.contextPath}/attendee/dashboard" class="es-btn es-btn-primary w-100">
                                View My Pass in Dashboard
                            </a>
                        </c:when>

                        <c:when test="${empty eventDto.tickets or eventDto.soldOut}">
                            <div class="alert alert-warning border-0 mb-0" style="background: rgba(245,158,11,0.15); color: #fde68a;">
                                <i class="bi bi-exclamation-circle me-2"></i>
                                No tickets are currently available for this event.
                            </div>
                        </c:when>

                        <c:when test="${empty sessionScope.user}">
                            <div class="d-flex flex-column gap-2 mb-3">
                                <c:forEach var="t" items="${eventDto.tickets}">
                                    <div class="p-3 rounded-3 d-flex justify-content-between align-items-center" style="background: rgba(255,255,255,0.04); border: 1px solid var(--es-border);">
                                        <div>
                                            <div class="fw-bold text-white"><c:out value="${t.ticketType}" /></div>
                                            <div class="small" style="color: var(--es-text-muted);">${t.availableQuantity} remaining</div>
                                        </div>
                                        <div class="es-mono fw-bold text-white">
                                            <c:choose>
                                                <c:when test="${t.price <= 0}">FREE</c:when>
                                                <c:otherwise>₹${t.price}</c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                            <a href="${pageContext.request.contextPath}/login" class="es-btn es-btn-primary w-100">
                                Sign In as Attendee to Book
                            </a>
                        </c:when>

                        <c:when test="${sessionScope.user.role != 'ATTENDEE'}">
                            <div class="alert alert-info border-0 mb-0" style="background: rgba(139,92,246,0.16); color: #e9d5ff;">
                                Signed in as <strong>${sessionScope.user.role.displayName}</strong>. Ticket booking is available for Attendee accounts.
                            </div>
                        </c:when>

                        <c:otherwise>
                            <form action="${pageContext.request.contextPath}/attendee/dashboard" method="post">
                                <input type="hidden" name="action" value="register">
                                <input type="hidden" name="eventId" value="${eventDto.event.id}">
                                <input type="hidden" name="eventTitle" value="<c:out value='${eventDto.event.title}' />">

                                <div class="d-flex flex-column gap-2 mb-4">
                                    <c:forEach var="t" items="${eventDto.tickets}" varStatus="st">
                                        <label class="p-3 rounded-3 d-flex justify-content-between align-items-center" style="background: rgba(255,255,255,0.04); border: 1px solid var(--es-border); cursor: pointer;">
                                            <div class="d-flex align-items-center gap-2">
                                                <input class="form-check-input mt-0" type="radio" name="ticketId"
                                                       value="${t.id}" ${t.availableQuantity <= 0 ? 'disabled' : (st.first ? 'checked' : '')} required>
                                                <div>
                                                    <div class="fw-bold text-white"><c:out value="${t.ticketType}" /></div>
                                                    <div class="small" style="color: var(--es-text-muted);">${t.availableQuantity} remaining</div>
                                                </div>
                                            </div>
                                            <span class="es-mono fw-bold text-white">
                                                <c:choose>
                                                    <c:when test="${t.price <= 0}">FREE</c:when>
                                                    <c:otherwise>₹${t.price}</c:otherwise>
                                                </c:choose>
                                            </span>
                                        </label>
                                    </c:forEach>
                                </div>

                                <button type="submit" class="es-btn es-btn-primary w-100 py-2">
                                    <i class="bi bi-ticket-perforated-fill"></i> Confirm &amp; Book Ticket
                                </button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
