<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Create New Event — EventSphere Organizer</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <div class="row justify-content-center">
            <div class="col-lg-8">
                <div class="mb-4 d-flex justify-content-between align-items-center">
                    <a href="${pageContext.request.contextPath}/organizer/dashboard" class="es-btn es-btn-glass es-btn-sm">
                        <i class="bi bi-arrow-left"></i> Back to Studio
                    </a>
                    <span class="es-eyebrow"><i class="bi bi-calendar-plus"></i> Event Creation</span>
                </div>

                <c:if test="${not empty sessionScope.errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show border-0 mb-4" style="background: rgba(239,68,68,0.16); color: #fecaca;" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${sessionScope.errorMessage}" />
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <% session.removeAttribute("errorMessage"); %>
                </c:if>

                <div class="es-panel-glass p-4 p-md-5">
                    <h2 class="es-display fw-bold text-white mb-1">Create New Event</h2>
                    <p class="small mb-4" style="color: var(--es-text-muted);">
                        Submit your event proposal for administrator approval. You can configure ticket tiers immediately after creation.
                    </p>

                    <div class="p-3 rounded-3 mb-4 small" style="background: rgba(139,92,246,0.10); border: 1px solid rgba(139,92,246,0.28); color: var(--es-text-soft);">
                        <i class="bi bi-info-circle-fill me-2" style="color: #c084fc;"></i>
                        <strong>Governance Pipeline:</strong> New events start as <strong>PENDING</strong> until approved by an Administrator for public catalog publication.
                    </div>

                    <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                        <input type="hidden" name="action" value="create">

                        <div class="mb-3">
                            <label for="title" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Event Title <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="title" name="title"
                                   placeholder="e.g. Annual Robotics & AI Exhibition 2026" required>
                        </div>

                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label for="date" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Event Date <span class="text-danger">*</span></label>
                                <input type="date" class="form-control" id="date" name="date" required>
                            </div>
                            <div class="col-md-6">
                                <label for="time" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Event Time <span class="text-danger">*</span></label>
                                <input type="time" class="form-control" id="time" name="time" value="09:00" required>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label for="venue" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Venue / Facility Location <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="venue" name="venue"
                                   placeholder="e.g. Science Complex Auditorium, Building 4" required>
                        </div>

                        <div class="mb-4">
                            <label for="description" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Description &amp; Agenda</label>
                            <textarea class="form-control" id="description" name="description" rows="5"
                                      placeholder="Provide event context, scheduling overview, speaker info, and expectations for attendees..."></textarea>
                        </div>

                        <div class="d-flex justify-content-between align-items-center">
                            <a href="${pageContext.request.contextPath}/organizer/dashboard" class="es-btn es-btn-glass">Cancel</a>
                            <button type="submit" class="es-btn es-btn-primary">
                                <i class="bi bi-check-lg"></i> Create &amp; Submit Event
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
