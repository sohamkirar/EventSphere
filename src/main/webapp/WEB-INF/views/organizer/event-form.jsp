<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create New Event - EventSphere Organizer</title>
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

    <!-- Sub Navigation / Breadcrumb -->
    <div class="bg-white border-bottom shadow-sm mb-4">
        <div class="container py-2 d-flex justify-content-between align-items-center">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0 small">
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/organizer/dashboard" class="text-decoration-none">Organizer Studio</a></li>
                    <li class="breadcrumb-item active" aria-current="page">Create New Event</li>
                </ol>
            </nav>
            <a href="${pageContext.request.contextPath}/organizer/dashboard" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Cancel
            </a>
        </div>
    </div>

    <!-- Main Container -->
    <main class="container mb-5">
        <div class="row justify-content-center">
            <div class="col-lg-8">

                <!-- Flash Alerts -->
                <c:if test="${not empty sessionScope.errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i> <c:out value="${sessionScope.errorMessage}" />
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                    <% session.removeAttribute("errorMessage"); %>
                </c:if>

                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white py-3 border-0">
                        <h5 class="fw-bold mb-1 text-dark"><i class="bi bi-calendar-plus text-primary me-2"></i>Create New Event</h5>
                        <p class="text-muted small mb-0">Fill in the event details below to submit your proposal for Administrator review.</p>
                    </div>
                    <div class="card-body p-4 pt-2">

                        <div class="p-3 bg-light rounded-3 mb-4 small text-secondary border">
                            <i class="bi bi-info-circle-fill text-primary me-1"></i>
                            <b>Governance Pipeline:</b> Once submitted, the event will have <b>PENDING</b> status until an Administrator reviews and approves it for catalog publication. You can configure ticket tiers and quotas right after creating the event.
                        </div>

                        <form action="${pageContext.request.contextPath}/organizer/events" method="post">
                            <input type="hidden" name="action" value="create">

                            <div class="mb-3">
                                <label for="title" class="form-label small fw-semibold">Event Title <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="title" name="title" placeholder="e.g. Annual Robotics &amp; AI Exhibition 2026" required>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label for="date" class="form-label small fw-semibold">Event Date <span class="text-danger">*</span></label>
                                    <input type="date" class="form-control" id="date" name="date" required>
                                </div>
                                <div class="col-md-6">
                                    <label for="time" class="form-label small fw-semibold">Event Time <span class="text-danger">*</span></label>
                                    <input type="time" class="form-control" id="time" name="time" value="09:00" required>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="venue" class="form-label small fw-semibold">Venue / Facility Location <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="venue" name="venue" placeholder="e.g. Science Complex Auditorium, Building 4" required>
                            </div>

                            <div class="mb-4">
                                <label for="description" class="form-label small fw-semibold">Description &amp; Agenda</label>
                                <textarea class="form-control" id="description" name="description" rows="5" placeholder="Provide event context, scheduling overview, speaker info, and expectations for attendees..."></textarea>
                            </div>

                            <div class="d-flex justify-content-between align-items-center">
                                <a href="${pageContext.request.contextPath}/organizer/dashboard" class="btn btn-light px-4">Cancel</a>
                                <button type="submit" class="btn btn-primary px-4 shadow-sm">
                                    <i class="bi bi-check-lg me-1"></i> Create &amp; Submit Event
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
