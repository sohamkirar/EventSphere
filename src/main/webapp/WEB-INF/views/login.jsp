<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Sign In — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5 d-flex align-items-center justify-content-center" style="min-height: calc(100vh - 180px);">
        <div class="row w-100 justify-content-center align-items-center g-4">
            <div class="col-lg-5 d-none d-lg-block">
                <span class="es-eyebrow mb-3"><i class="bi bi-shield-lock-fill"></i> EventSphere Access</span>
                <h1 class="es-display fw-bold display-5 text-white mb-3">
                    Step Back Into <span class="es-text-accent">The Arena.</span>
                </h1>
                <p class="mb-4" style="color: var(--es-text-soft); line-height: 1.7;">
                    Access your digital passes, manage live events, or oversee platform governance from one unified portal.
                </p>
                <div class="es-ticket-stub" style="max-width: 360px;" data-es-tilt>
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="small fw-bold text-uppercase" style="color: #d8b4fe;">All-Access Portal</span>
                        <span class="es-status es-status--approved">SECURE</span>
                    </div>
                    <div class="es-display fw-bold fs-5 text-white">Attendee &bull; Organizer &bull; Admin</div>
                    <div class="es-ticket-divider"></div>
                    <div class="small" style="color: var(--es-text-muted);">PBKDF2-HMAC-SHA256 Encrypted Session</div>
                </div>
            </div>

            <div class="col-md-8 col-lg-5">
                <div class="es-panel-glass p-4 p-md-5">
                    <div class="mb-4">
                        <h2 class="es-display fw-bold text-white mb-1">Welcome Back</h2>
                        <p class="small mb-0" style="color: var(--es-text-muted);">Sign in to access your EventSphere portal</p>
                    </div>

                    <c:if test="${not empty errorMessage}">
                        <div class="alert alert-danger d-flex align-items-center small py-2 border-0" style="background: rgba(239,68,68,0.16); color: #fecaca;" role="alert">
                            <i class="bi bi-exclamation-triangle-fill me-2 flex-shrink-0"></i>
                            <div><c:out value="${errorMessage}" /></div>
                        </div>
                    </c:if>

                    <c:if test="${param.logout == 'true'}">
                        <div class="alert alert-success d-flex align-items-center small py-2 border-0" style="background: rgba(16,185,129,0.16); color: #a7f3d0;" role="alert">
                            <i class="bi bi-check-circle-fill me-2 flex-shrink-0"></i>
                            <div>You have been safely signed out.</div>
                        </div>
                    </c:if>

                    <c:if test="${param.registered == 'true'}">
                        <div class="alert alert-success d-flex align-items-center small py-2 border-0" style="background: rgba(16,185,129,0.16); color: #a7f3d0;" role="alert">
                            <i class="bi bi-check-circle-fill me-2 flex-shrink-0"></i>
                            <div>Account created successfully! Please sign in.</div>
                        </div>
                    </c:if>

                    <c:if test="${param.authRequired == 'true'}">
                        <div class="alert alert-warning d-flex align-items-center small py-2 border-0" style="background: rgba(245,158,11,0.16); color: #fde68a;" role="alert">
                            <i class="bi bi-shield-exclamation me-2 flex-shrink-0"></i>
                            <div>Authentication required. Please sign in to continue.</div>
                        </div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
                        <div class="mb-3">
                            <label for="email" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Email Address</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                <input type="email" class="form-control" id="email" name="email"
                                       placeholder="name@eventsphere.edu"
                                       value="<c:out value='${email}' />" required autofocus>
                            </div>
                        </div>

                        <div class="mb-4">
                            <label for="password" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Password</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-key"></i></span>
                                <input type="password" class="form-control" id="password" name="password"
                                       placeholder="Enter your password" required>
                            </div>
                        </div>

                        <button type="submit" class="es-btn es-btn-primary w-100 py-2">
                            <i class="bi bi-box-arrow-in-right"></i> Sign In
                        </button>
                    </form>

                    <div class="text-center mt-4 pt-3 border-top small" style="border-color: rgba(255,255,255,0.08) !important; color: var(--es-text-muted);">
                        New to EventSphere?
                        <a href="${pageContext.request.contextPath}/register" class="text-decoration-none fw-semibold" style="color: #d8b4fe;">
                            Create an account
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
