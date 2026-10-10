<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - EventSphere</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- EventSphere Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
    <style>
        .login-card {
            max-width: 440px;
            margin: 4rem auto;
            border-radius: 16px;
            box-shadow: var(--es-shadow);
            border: 1px solid var(--es-border);
            background: #ffffff;
            padding: 2.5rem;
        }
        .demo-credentials-box {
            background-color: #f8fafc;
            border: 1px dashed var(--es-border);
            border-radius: 10px;
            padding: 1rem;
            margin-top: 1.5rem;
            font-size: 0.85rem;
        }
    </style>
</head>
<body class="bg-light">

    <!-- Navbar -->
    <nav class="navbar navbar-custom">
        <div class="container">
            <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/">
                <i class="bi bi-calendar-event-fill"></i>
                <span>Event<b>Sphere</b></span>
            </a>
            <a href="${pageContext.request.contextPath}/" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Home
            </a>
        </div>
    </nav>

    <!-- Main Container -->
    <main class="container">
        <div class="login-card">
            <div class="text-center mb-4">
                <div class="d-inline-flex align-items-center justify-content-center bg-primary bg-opacity-10 text-primary rounded-circle mb-3" style="width: 56px; height: 56px;">
                    <i class="bi bi-lock-fill fs-3"></i>
                </div>
                <h3 class="fw-bold text-dark">Welcome Back</h3>
                <p class="text-muted small">Sign in to access your EventSphere portal</p>
            </div>

            <!-- Feedback Messages -->
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger d-flex align-items-center small py-2" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2 flex-shrink-0"></i>
                    <div><c:out value="${errorMessage}" /></div>
                </div>
            </c:if>

            <c:if test="${param.logout == 'true'}">
                <div class="alert alert-success d-flex align-items-center small py-2" role="alert">
                    <i class="bi bi-check-circle-fill me-2 flex-shrink-0"></i>
                    <div>You have been safely signed out.</div>
                </div>
            </c:if>

            <c:if test="${param.authRequired == 'true'}">
                <div class="alert alert-warning d-flex align-items-center small py-2" role="alert">
                    <i class="bi bi-shield-exclamation me-2 flex-shrink-0"></i>
                    <div>Authentication required. Please sign in to continue.</div>
                </div>
            </c:if>

            <!-- Login Form -->
            <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
                <div class="mb-3">
                    <label for="email" class="form-label small fw-semibold text-secondary">Email Address</label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi bi-envelope text-muted"></i></span>
                        <input type="email" class="form-control" id="email" name="email"
                               placeholder="name@eventsphere.edu"
                               value="<c:out value='${email}' />" required autofocus>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="password" class="form-label small fw-semibold text-secondary">Password</label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi bi-key text-muted"></i></span>
                        <input type="password" class="form-control" id="password" name="password"
                               placeholder="Enter your password" required>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold mt-2">
                    <i class="bi bi-box-arrow-in-right me-1"></i> Sign In
                </button>
            </form>

            <!-- Academic Evaluation / Demo Credentials Reference -->
            <div class="demo-credentials-box text-secondary">
                <div class="fw-bold mb-1 text-dark">
                    <i class="bi bi-info-circle-fill text-primary me-1"></i> Demo Evaluation Accounts
                </div>
                <div class="d-flex flex-column gap-1 small mt-2">
                    <div><b>Admin:</b> <code>admin@eventsphere.edu</code> &bull; <code>Admin@123</code></div>
                    <div><b>Organizer:</b> <code>organizer@eventsphere.edu</code> &bull; <code>Organizer@123</code></div>
                    <div><b>Attendee:</b> <code>attendee@eventsphere.edu</code> &bull; <code>Attendee@123</code></div>
                </div>
            </div>
        </div>
    </main>

    <!-- Bootstrap 5 JavaScript Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
</body>
</html>
