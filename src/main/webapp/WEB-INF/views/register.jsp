<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Create Account — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5 d-flex align-items-center justify-content-center" style="min-height: calc(100vh - 180px);">
        <div class="row w-100 justify-content-center">
            <div class="col-md-8 col-lg-6 col-xl-5">
                <div class="es-panel-glass p-4 p-md-5">
                    <div class="mb-4">
                        <span class="es-eyebrow mb-2"><i class="bi bi-person-plus-fill"></i> Join EventSphere</span>
                        <h2 class="es-display fw-bold text-white mb-1">Create Your Account</h2>
                        <p class="small mb-0" style="color: var(--es-text-muted);">Book passes as an Attendee or launch events as an Organizer.</p>
                    </div>

                    <c:if test="${not empty errorMessage}">
                        <div class="alert alert-danger d-flex align-items-center small py-2 border-0" style="background: rgba(239,68,68,0.16); color: #fecaca;" role="alert">
                            <i class="bi bi-exclamation-triangle-fill me-2 flex-shrink-0"></i>
                            <div><c:out value="${errorMessage}" /></div>
                        </div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/register" method="post" autocomplete="off">
                        <div class="mb-3">
                            <label for="name" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Full Name</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-person"></i></span>
                                <input type="text" class="form-control" id="name" name="name"
                                       placeholder="Alex Rivera"
                                       value="<c:out value='${name}' />" required autofocus>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label for="email" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Email Address</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                <input type="email" class="form-control" id="email" name="email"
                                       placeholder="you@example.com"
                                       value="<c:out value='${email}' />" required>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label for="role" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Account Type</label>
                            <select class="form-select" id="role" name="role">
                                <option value="ATTENDEE" ${selectedRole == 'ATTENDEE' or param.role == 'ATTENDEE' ? 'selected' : ''}>Attendee — Discover &amp; Book Tickets</option>
                                <option value="EVENT_ORGANIZER" ${selectedRole == 'EVENT_ORGANIZER' or param.role == 'EVENT_ORGANIZER' ? 'selected' : ''}>Event Organizer — Create &amp; Manage Events</option>
                            </select>
                        </div>

                        <div class="row g-3 mb-4">
                            <div class="col-sm-6">
                                <label for="password" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Password</label>
                                <input type="password" class="form-control" id="password" name="password"
                                       placeholder="Min 6 characters" minlength="6" required>
                            </div>
                            <div class="col-sm-6">
                                <label for="confirmPassword" class="form-label small fw-semibold" style="color: var(--es-text-soft);">Confirm Password</label>
                                <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                                       placeholder="Re-enter password" minlength="6" required>
                            </div>
                        </div>

                        <button type="submit" class="es-btn es-btn-primary w-100 py-2">
                            <i class="bi bi-sparkles"></i> Create Account
                        </button>
                    </form>

                    <div class="text-center mt-4 pt-3 border-top small" style="border-color: rgba(255,255,255,0.08) !important; color: var(--es-text-muted);">
                        Already have an account?
                        <a href="${pageContext.request.contextPath}/login" class="text-decoration-none fw-semibold" style="color: #d8b4fe;">
                            Sign in here
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
