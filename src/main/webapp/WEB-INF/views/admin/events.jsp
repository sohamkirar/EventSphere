<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Event Approvals - EventSphere Admin</title>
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
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/dashboard">
                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/users">
                        <i class="bi bi-people-fill me-1"></i> Users
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link active bg-primary" href="${pageContext.request.contextPath}/admin/events">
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

    <!-- Main Content -->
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

        <!-- Page Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold mb-1">Event Verification &amp; Approvals</h3>
                <p class="text-muted small mb-0">Review organizer event submissions, evaluate guidelines compliance, and approve for public catalog listing.</p>
            </div>
            <!-- Filter Pills -->
            <div class="btn-group" role="group">
                <a href="${pageContext.request.contextPath}/admin/events?filter=ALL"
                   class="btn btn-sm ${selectedFilter == 'ALL' ? 'btn-primary' : 'btn-outline-secondary'}">
                    All Events
                </a>
                <a href="${pageContext.request.contextPath}/admin/events?filter=PENDING"
                   class="btn btn-sm ${selectedFilter == 'PENDING' ? 'btn-warning text-dark fw-semibold' : 'btn-outline-warning'}">
                    <i class="bi bi-hourglass-split me-1"></i> Pending
                </a>
                <a href="${pageContext.request.contextPath}/admin/events?filter=APPROVED"
                   class="btn btn-sm ${selectedFilter == 'APPROVED' ? 'btn-success fw-semibold' : 'btn-outline-success'}">
                    <i class="bi bi-check-circle me-1"></i> Approved
                </a>
                <a href="${pageContext.request.contextPath}/admin/events?filter=REJECTED"
                   class="btn btn-sm ${selectedFilter == 'REJECTED' ? 'btn-danger fw-semibold' : 'btn-outline-danger'}">
                    <i class="bi bi-x-circle me-1"></i> Rejected
                </a>
            </div>
        </div>

        <!-- Events Table Card -->
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                <h6 class="fw-bold mb-0 text-dark">
                    <i class="bi bi-calendar-event me-2 text-primary"></i> Submissions in Review (${events.size()})
                </h6>
            </div>
            <div class="card-body p-0">
                <c:choose>
                    <c:when test="${empty events}">
                        <div class="p-5 text-center text-muted">
                            <i class="bi bi-calendar2-x fs-1 text-secondary opacity-50 d-block mb-3"></i>
                            <h6>No events match the selected filter.</h6>
                            <p class="small mb-0">Check other tabs or wait for organizers to publish new submissions.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-4">ID</th>
                                        <th>Event Title</th>
                                        <th>Organizer</th>
                                        <th>Date &amp; Time</th>
                                        <th>Venue</th>
                                        <th>Status</th>
                                        <th class="text-end pe-4">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="ev" items="${events}">
                                        <tr>
                                            <td class="ps-4 text-muted fw-semibold">#${ev.id}</td>
                                            <td>
                                                <div class="fw-bold text-dark"><c:out value="${ev.title}" /></div>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty ev.organizerName}">
                                                        <div class="small fw-semibold text-dark"><c:out value="${ev.organizerName}" /></div>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="small fw-semibold text-dark">Organizer #<c:out value="${ev.organizerId}" /></div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="small text-dark fw-semibold"><i class="bi bi-calendar3 me-1 text-secondary"></i><c:out value="${ev.date}" /><c:if test="${not empty ev.time}"> &bull; <c:out value="${ev.time}" /></c:if></div>
                                            </td>
                                            <td>
                                                <small class="text-muted"><i class="bi bi-geo-alt me-1 text-secondary"></i><c:out value="${ev.venue}" /></small>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${ev.status == 'PENDING'}">
                                                        <span class="badge badge-status badge-pending">PENDING</span>
                                                    </c:when>
                                                    <c:when test="${ev.status == 'APPROVED'}">
                                                        <span class="badge badge-status badge-approved">APPROVED</span>
                                                    </c:when>
                                                    <c:when test="${ev.status == 'REJECTED'}">
                                                        <span class="badge badge-status badge-rejected">REJECTED</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary-subtle text-secondary">${ev.status}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-end pe-4">
                                                <div class="d-inline-flex gap-1 align-items-center">
                                                    <!-- Inspect Details Button -->
                                                    <button type="button" class="btn btn-sm btn-outline-secondary"
                                                            onclick="viewEventDetails('${ev.id}', '<c:out value="${ev.title}" />', '<c:out value="${ev.description}" />', '<c:out value="${ev.venue}" />', '<c:out value="${ev.date}" />', '${ev.status}')"
                                                            data-bs-toggle="modal" data-bs-target="#eventDetailsModal">
                                                        <i class="bi bi-eye"></i> Details
                                                    </button>

                                                    <!-- Approve Form -->
                                                    <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="approve">
                                                        <input type="hidden" name="eventId" value="${ev.id}">
                                                        <button type="submit" class="btn btn-sm btn-success"
                                                                <c:if test="${ev.status == 'APPROVED'}">disabled</c:if>>
                                                            <i class="bi bi-check-lg"></i> Approve
                                                        </button>
                                                    </form>

                                                    <!-- Reject Form -->
                                                    <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="reject">
                                                        <input type="hidden" name="eventId" value="${ev.id}">
                                                        <button type="submit" class="btn btn-sm btn-outline-danger"
                                                                <c:if test="${ev.status == 'REJECTED'}">disabled</c:if>>
                                                            <i class="bi bi-x-lg"></i> Reject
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

    </main>

    <!-- Modal: Event Details -->
    <div class="modal fade" id="eventDetailsModal" tabindex="-1" aria-labelledby="eventDetailsModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content rounded-4 border-0 shadow">
                <div class="modal-header border-bottom-0 pb-0">
                    <div>
                        <span id="detailStatusBadge" class="badge badge-status mb-1">STATUS</span>
                        <h5 class="modal-title fw-bold" id="detailTitle">Event Title</h5>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body py-3">
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <div class="p-3 bg-light rounded-3">
                                <small class="text-muted fw-semibold d-block">Scheduled Date</small>
                                <div id="detailDate" class="fw-bold text-dark mt-1">Date</div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="p-3 bg-light rounded-3">
                                <small class="text-muted fw-semibold d-block">Venue / Location</small>
                                <div id="detailVenue" class="fw-bold text-dark mt-1">Venue</div>
                            </div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="small text-muted fw-semibold">Event Description &amp; Scope</label>
                        <p id="detailDescription" class="mt-1 text-secondary p-3 bg-white border rounded-3 small">Description...</p>
                    </div>
                </div>
                <div class="modal-footer border-top-0 pt-0">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>

    <script>
        function viewEventDetails(id, title, desc, venue, date, status) {
            document.getElementById('detailTitle').innerText = title;
            document.getElementById('detailDescription').innerText = desc && desc.length > 0 ? desc : "No description provided.";
            document.getElementById('detailVenue').innerText = venue;
            document.getElementById('detailDate').innerText = date;

            const badge = document.getElementById('detailStatusBadge');
            badge.innerText = status;
            badge.className = 'badge badge-status';
            if (status === 'APPROVED') {
                badge.classList.add('badge-approved');
            } else if (status === 'PENDING') {
                badge.classList.add('badge-pending');
            } else {
                badge.classList.add('badge-rejected');
            }
        }
    </script>
</body>
</html>
