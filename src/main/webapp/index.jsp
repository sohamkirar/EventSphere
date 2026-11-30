<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>EventSphere - Online Event Management System</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- EventSphere Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body>

    <!-- Navigation Bar -->
    <header>
        <nav class="navbar navbar-expand-lg navbar-custom">
            <div class="container">
                <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/">
                    <i class="bi bi-calendar-event-fill"></i>
                    <span>Event<b>Sphere</b></span>
                </a>
                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarMain" aria-controls="navbarMain" aria-expanded="false" aria-label="Toggle navigation">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navbarMain">
                    <ul class="navbar-nav ms-auto align-items-lg-center gap-2">
                        <li class="nav-item">
                            <a class="nav-link text-dark fw-medium" href="#overview">Overview</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-dark fw-medium" href="#roles">User Roles</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-dark fw-medium" href="#architecture">Architecture</a>
                        </li>
                        <c:choose>
                            <c:when test="${not empty sessionScope.user}">
                                <li class="nav-item ms-lg-2">
                                    <a href="${pageContext.request.contextPath}${sessionScope.user.role.dashboardUrl}" class="btn btn-primary btn-sm px-3">
                                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                                    </a>
                                </li>
                                <li class="nav-item">
                                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">
                                        <i class="bi bi-box-arrow-right me-1"></i> Sign Out
                                    </a>
                                </li>
                            </c:when>
                            <c:otherwise>
                                <li class="nav-item ms-lg-2">
                                    <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-sm px-3">
                                        <i class="bi bi-box-arrow-in-right me-1"></i> Sign In
                                    </a>
                                </li>
                            </c:otherwise>
                        </c:choose>
                    </ul>
                </div>
            </div>
        </nav>
    </header>

    <!-- Main Content Area -->
    <main>
        <!-- Hero Section -->
        <section class="hero-section text-center text-lg-start">
            <div class="container">
                <div class="row align-items-center">
                    <div class="col-lg-8">
                        <span class="hero-badge">
                            <i class="bi bi-mortarboard-fill me-1"></i> Academic Project Foundation
                        </span>
                        <h1 class="hero-title">Online Event Management System</h1>
                        <p class="hero-subtitle">
                            EventSphere is an enterprise-grade MVC web application designed for seamless event creation, ticketing, scheduling, and role-based attendee management built on Jakarta EE 10 standards.
                        </p>
                        <div class="d-flex flex-wrap gap-2">
                            <span class="tech-pill"><span class="tech-pill-dot bg-primary"></span>Java 25</span>
                            <span class="tech-pill"><span class="tech-pill-dot bg-info"></span>Jakarta Servlets 6.0</span>
                            <span class="tech-pill"><span class="tech-pill-dot bg-warning"></span>JSP 3.1 &amp; JSTL</span>
                            <span class="tech-pill"><span class="tech-pill-dot bg-secondary"></span>Apache Tomcat 10.1</span>
                            <span class="tech-pill"><span class="tech-pill-dot bg-danger"></span>JDBC &amp; PostgreSQL (Supabase)</span>
                            <span class="tech-pill"><span class="tech-pill-dot bg-success"></span>Bootstrap 5</span>
                        </div>
                    </div>
                    <div class="col-lg-4 d-none d-lg-block text-center">
                        <div class="p-4 bg-white bg-opacity-10 rounded-4 border border-white border-opacity-25 shadow-sm">
                            <i class="bi bi-diagram-3 display-1 text-white"></i>
                            <h5 class="text-white mt-3 mb-1">Layered MVC Architecture</h5>
                            <p class="text-white-50 small mb-0">Presentation &bull; Controller &bull; Service &bull; DAO &bull; Database</p>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- System Roles Section -->
        <section id="roles" class="py-5">
            <div class="container">
                <div class="text-center mb-5">
                    <h2 class="fw-bold">Platform Roles &amp; Capabilities</h2>
                    <p class="text-muted">Tailored workflows designed for administrators, organizers, and attendees.</p>
                </div>

                <div class="row g-4">
                    <!-- Admin Card -->
                    <div class="col-md-4">
                        <div class="feature-card">
                            <div class="feature-icon-wrapper icon-admin">
                                <i class="bi bi-shield-lock-fill"></i>
                            </div>
                            <h4 class="fw-bold mb-2">Administrator</h4>
                            <p class="text-muted small mb-3">Complete governance over users, system parameters, and event compliance.</p>
                            <ul class="list-unstyled small d-flex flex-column gap-2 mb-0 text-secondary">
                                <li><i class="bi bi-check2 text-danger me-2"></i>User &amp; role management (CRUD)</li>
                                <li><i class="bi bi-check2 text-danger me-2"></i>Event submission approval/rejection</li>
                                <li><i class="bi bi-check2 text-danger me-2"></i>Ticket sales &amp; registration analytics</li>
                                <li><i class="bi bi-check2 text-danger me-2"></i>Audit trail &amp; activity monitoring</li>
                            </ul>
                        </div>
                    </div>

                    <!-- Organizer Card -->
                    <div class="col-md-4">
                        <div class="feature-card">
                            <div class="feature-icon-wrapper icon-organizer">
                                <i class="bi bi-megaphone-fill"></i>
                            </div>
                            <h4 class="fw-bold mb-2">Event Organizer</h4>
                            <p class="text-muted small mb-3">End-to-end event production, tier pricing, and attendee relations.</p>
                            <ul class="list-unstyled small d-flex flex-column gap-2 mb-0 text-secondary">
                                <li><i class="bi bi-check2 text-primary me-2"></i>Create and edit event schedules</li>
                                <li><i class="bi bi-check2 text-primary me-2"></i>Ticket tiers, price &amp; quota controls</li>
                                <li><i class="bi bi-check2 text-primary me-2"></i>Registered attendee roster tracking</li>
                                <li><i class="bi bi-check2 text-primary me-2"></i>Direct updates &amp; announcements</li>
                            </ul>
                        </div>
                    </div>

                    <!-- Attendee Card -->
                    <div class="col-md-4">
                        <div class="feature-card">
                            <div class="feature-icon-wrapper icon-attendee">
                                <i class="bi bi-ticket-perforated-fill"></i>
                            </div>
                            <h4 class="fw-bold mb-2">Attendee</h4>
                            <p class="text-muted small mb-3">Frictionless discovery, reservations, and personal schedule management.</p>
                            <ul class="list-unstyled small d-flex flex-column gap-2 mb-0 text-secondary">
                                <li><i class="bi bi-check2 text-info me-2"></i>Explore verified upcoming events</li>
                                <li><i class="bi bi-check2 text-info me-2"></i>Ticket selection &amp; registration</li>
                                <li><i class="bi bi-check2 text-info me-2"></i>Registration history &amp; receipts</li>
                                <li><i class="bi bi-check2 text-info me-2"></i>Notification feed &amp; profile controls</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Architecture Flow Section -->
        <section id="architecture" class="py-5 bg-white border-top border-bottom">
            <div class="container">
                <div class="text-center mb-5">
                    <h2 class="fw-bold">Clean Architectural Pipeline</h2>
                    <p class="text-muted">Strict adherence to enterprise separation of concerns without heavyweight frameworks.</p>
                </div>

                <div class="row justify-content-center">
                    <div class="col-lg-10">
                        <div class="card border rounded-4 shadow-sm p-4">
                            <div class="row text-center g-3 align-items-center">
                                <div class="col-md">
                                    <div class="p-3 bg-light rounded-3 border">
                                        <div class="fw-bold text-primary">Presentation</div>
                                        <div class="small text-muted">JSP &bull; Bootstrap 5</div>
                                    </div>
                                </div>
                                <div class="col-md-auto d-none d-md-block text-muted">
                                    <i class="bi bi-arrow-right fs-4"></i>
                                </div>
                                <div class="col-md">
                                    <div class="p-3 bg-light rounded-3 border">
                                        <div class="fw-bold text-success">Controller</div>
                                        <div class="small text-muted">Jakarta Servlets</div>
                                    </div>
                                </div>
                                <div class="col-md-auto d-none d-md-block text-muted">
                                    <i class="bi bi-arrow-right fs-4"></i>
                                </div>
                                <div class="col-md">
                                    <div class="p-3 bg-light rounded-3 border">
                                        <div class="fw-bold text-info">Service Layer</div>
                                        <div class="small text-muted">Business Logic &amp; Threading</div>
                                    </div>
                                </div>
                                <div class="col-md-auto d-none d-md-block text-muted">
                                    <i class="bi bi-arrow-right fs-4"></i>
                                </div>
                                <div class="col-md">
                                    <div class="p-3 bg-light rounded-3 border">
                                        <div class="fw-bold text-warning">DAO Layer</div>
                                        <div class="small text-muted">JDBC &amp; SQL Operations</div>
                                    </div>
                                </div>
                                <div class="col-md-auto d-none d-md-block text-muted">
                                    <i class="bi bi-arrow-right fs-4"></i>
                                </div>
                                <div class="col-md">
                                    <div class="p-3 bg-light rounded-3 border">
                                        <div class="fw-bold text-danger">Persistence</div>
                                        <div class="small text-muted">PostgreSQL (Supabase) Database</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    </main>

    <!-- Footer -->
    <footer class="footer-custom">
        <div class="container text-center">
            <p class="mb-1 fw-medium text-dark">EventSphere &copy; 2026. Online Event Management System.</p>
            <p class="mb-0 text-muted small">Standardized Java Web Project &bull; Tomcat 10.1 Compatible &bull; Jakarta EE 10</p>
        </div>
    </footer>

    <!-- Bootstrap 5 JavaScript Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
