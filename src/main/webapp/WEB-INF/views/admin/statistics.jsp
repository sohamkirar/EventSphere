<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Platform Analytics &amp; Statistics - EventSphere Admin</title>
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
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/events">
                        <i class="bi bi-calendar-check-fill me-1"></i> Event Approvals
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link active bg-primary" href="${pageContext.request.contextPath}/admin/statistics">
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

        <!-- Page Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold mb-1">Platform Analytics &amp; Telemetry</h3>
                <p class="text-muted small mb-0">Live JDBC aggregated statistics reflecting user adoption, event queues, and revenue streams.</p>
            </div>
            <div class="text-muted small">
                <i class="bi bi-clock-history me-1"></i> Live Computed Metrics
            </div>
        </div>

        <!-- 4 Primary KPI Cards -->
        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Total Users</div>
                            <div class="fs-3 fw-bold text-dark mt-1">${stats.totalUsers}</div>
                            <div class="text-muted small mt-1">Platform Accounts</div>
                        </div>
                        <div class="p-3 bg-primary bg-opacity-10 text-primary rounded-4">
                            <i class="bi bi-people-fill fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Pending Reviews</div>
                            <div class="fs-3 fw-bold text-warning mt-1">${stats.pendingEvents}</div>
                            <div class="text-muted small mt-1">Awaiting Review</div>
                        </div>
                        <div class="p-3 bg-warning bg-opacity-10 text-warning rounded-4">
                            <i class="bi bi-hourglass-split fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Approved Events</div>
                            <div class="fs-3 fw-bold text-success mt-1">${stats.approvedEvents}</div>
                            <div class="text-muted small mt-1">Active in Catalog</div>
                        </div>
                        <div class="p-3 bg-success bg-opacity-10 text-success rounded-4">
                            <i class="bi bi-calendar-check-fill fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <div class="text-muted small fw-semibold text-uppercase">Total Revenue</div>
                            <div class="fs-3 fw-bold text-info mt-1">₹${stats.totalRevenue}</div>
                            <div class="text-muted small mt-1">Confirmed Sales</div>
                        </div>
                        <div class="p-3 bg-info bg-opacity-10 text-info rounded-4">
                            <i class="bi bi-currency-rupee fs-3"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Metric Details Sections -->
        <div class="row g-4">
            <!-- User Distribution Card -->
            <div class="col-lg-6">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-pie-chart-fill me-2 text-primary"></i>User Demographic Distribution</h6>
                    </div>
                    <div class="card-body pt-0">
                        <div class="p-3 bg-light rounded-3 mb-3">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="fw-semibold">Attendees</span>
                                <span class="badge bg-info-subtle text-info fs-6">${stats.totalAttendees}</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="fw-semibold">Event Organizers</span>
                                <span class="badge bg-primary-subtle text-primary fs-6">${stats.totalOrganizers}</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold">System Administrators</span>
                                <span class="badge bg-danger-subtle text-danger fs-6">${stats.totalUsers - stats.totalAttendees - stats.totalOrganizers}</span>
                            </div>
                        </div>

                        <div class="d-flex justify-content-between text-muted small">
                            <span>Aggregate Account Total:</span>
                            <span class="fw-bold text-dark">${stats.totalUsers} registered profiles</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Event Status Breakdown Card -->
            <div class="col-lg-6">
                <div class="card border-0 shadow-sm rounded-4 h-100">
                    <div class="card-header bg-white py-3 border-0">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-collection-play-fill me-2 text-success"></i>Event Lifecycle Breakdown</h6>
                    </div>
                    <div class="card-body pt-0">
                        <div class="p-3 bg-light rounded-3 mb-3">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="fw-semibold text-success"><i class="bi bi-check-circle-fill me-1"></i>Approved &amp; Live</span>
                                <span class="badge bg-success fs-6">${stats.approvedEvents}</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="fw-semibold text-warning"><i class="bi bi-hourglass-split me-1"></i>Under Review (Pending)</span>
                                <span class="badge bg-warning text-dark fs-6">${stats.pendingEvents}</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center">
                                <span class="fw-semibold text-danger"><i class="bi bi-x-circle-fill me-1"></i>Rejected Submissions</span>
                                <span class="badge bg-danger fs-6">${stats.rejectedEvents}</span>
                            </div>
                        </div>

                        <div class="d-flex justify-content-between text-muted small">
                            <span>Total Platform Events:</span>
                            <span class="fw-bold text-dark">${stats.totalEvents} submissions</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Registration and Ticketing Volume Card -->
            <div class="col-12">
                <div class="card border-0 shadow-sm rounded-4">
                    <div class="card-header bg-white py-3 border-0">
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-ticket-perforated-fill me-2 text-warning"></i>Registration &amp; Ticket Sales Overview</h6>
                    </div>
                    <div class="card-body pt-0">
                        <div class="row g-4 text-center">
                            <div class="col-md-4 border-end">
                                <div class="text-muted small text-uppercase fw-semibold">Total Registrations</div>
                                <div class="fs-2 fw-bold text-primary mt-2">${stats.totalRegistrations}</div>
                                <div class="small text-muted mt-1">Confirmed event attendances</div>
                            </div>
                            <div class="col-md-4 border-end">
                                <div class="text-muted small text-uppercase fw-semibold">Tickets Issued &amp; Sold</div>
                                <div class="fs-2 fw-bold text-success mt-2">${stats.totalTicketsSold}</div>
                                <div class="small text-muted mt-1">Claimed across all ticket types</div>
                            </div>
                            <div class="col-md-4">
                                <div class="text-muted small text-uppercase fw-semibold">Gross Ticket Revenue</div>
                                <div class="fs-2 fw-bold text-info mt-2">₹${stats.totalRevenue}</div>
                                <div class="small text-muted mt-1">Settled transaction volume</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </main>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
