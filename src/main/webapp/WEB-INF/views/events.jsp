<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Explore Events — EventSphere</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <div class="mb-4">
            <span class="es-eyebrow mb-2"><i class="bi bi-compass-fill"></i> Live Catalog</span>
            <h1 class="es-display fw-bold display-5 text-white mb-2">
                Explore <span class="es-text-accent">Live Events</span>
            </h1>
            <p class="small mb-0" style="color: var(--es-text-muted);">
                Browse verified, administrator-approved events with real-time ticket availability.
            </p>
        </div>

        <c:if test="${not empty notFoundMessage}">
            <div class="alert alert-warning border-0 mb-4" style="background: rgba(245,158,11,0.16); color: #fde68a;">
                <i class="bi bi-info-circle-fill me-2"></i><c:out value="${notFoundMessage}" />
            </div>
        </c:if>

        <!-- Search & Category Filter Bar -->
        <div class="es-panel p-3 p-md-4 mb-4">
            <form action="${pageContext.request.contextPath}/events" method="get" class="row g-3 align-items-center">
                <div class="col-lg-6">
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-search"></i></span>
                        <input type="text" class="form-control" name="q"
                               value="<c:out value='${searchQuery}' />"
                               placeholder="Search by event title, venue, or description...">
                        <c:if test="${not empty selectedCategory and selectedCategory != 'ALL'}">
                            <input type="hidden" name="category" value="${selectedCategory}">
                        </c:if>
                        <button type="submit" class="es-btn es-btn-primary es-btn-sm ms-2">Search</button>
                    </div>
                </div>
                <div class="col-lg-6 d-flex flex-wrap gap-2 justify-content-lg-end">
                    <a href="${pageContext.request.contextPath}/events?category=ALL"
                       class="es-portal-nav-link ${empty selectedCategory or selectedCategory == 'ALL' ? 'active' : ''}">All</a>
                    <a href="${pageContext.request.contextPath}/events?category=CONCERT"
                       class="es-portal-nav-link ${selectedCategory == 'CONCERT' ? 'active' : ''}">Concerts</a>
                    <a href="${pageContext.request.contextPath}/events?category=SPORTS"
                       class="es-portal-nav-link ${selectedCategory == 'SPORTS' ? 'active' : ''}">Sports</a>
                    <a href="${pageContext.request.contextPath}/events?category=TECHNOLOGY"
                       class="es-portal-nav-link ${selectedCategory == 'TECHNOLOGY' ? 'active' : ''}">Technology</a>
                    <a href="${pageContext.request.contextPath}/events?category=EDUCATION"
                       class="es-portal-nav-link ${selectedCategory == 'EDUCATION' ? 'active' : ''}">Education</a>
                </div>
            </form>
        </div>

        <!-- Event Grid -->
        <c:choose>
            <c:when test="${empty events}">
                <div class="es-panel p-5 text-center">
                    <i class="bi bi-calendar-x fs-1 es-text-accent d-block mb-3"></i>
                    <h4 class="es-display fw-bold text-white">No Matching Events Found</h4>
                    <p class="small mb-4" style="color: var(--es-text-muted);">
                        Try clearing your search filter or check back soon for newly approved events.
                    </p>
                    <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-glass">Reset Filters</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-4">
                    <c:forEach var="item" items="${events}">
                        <div class="col-md-6 col-lg-4">
                            <article class="es-event-card">
                                <div class="es-event-card-top es-carousel-art--${item.category}">
                                    <div class="es-date-pill">
                                        <strong>${item.dayOfMonth}</strong>
                                        <span>${item.monthShort}</span>
                                    </div>
                                    <span class="es-badge-cat">${item.categoryLabel}</span>
                                </div>
                                <div class="p-4 d-flex flex-column flex-grow-1 justify-content-between">
                                    <div>
                                        <h5 class="es-display fw-bold text-white mb-2">
                                            <c:out value="${item.event.title}" />
                                        </h5>
                                        <p class="small mb-3" style="color: var(--es-text-muted); display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden;">
                                            <c:out value="${item.event.description}" />
                                        </p>
                                    </div>
                                    <div>
                                        <div class="small mb-3" style="color: var(--es-text-soft);">
                                            <div><i class="bi bi-calendar3 me-2" style="color: #c084fc;"></i>${item.event.date}<c:if test="${not empty item.event.time}"> at ${item.event.time}</c:if></div>
                                            <div><i class="bi bi-geo-alt-fill me-2" style="color: #c084fc;"></i><c:out value="${item.event.venue}" /></div>
                                            <div><i class="bi bi-ticket-perforated me-2" style="color: #c084fc;"></i>${item.totalAvailable} passes left</div>
                                        </div>
                                        <div class="d-flex justify-content-between align-items-center pt-3 border-top" style="border-color: rgba(255,255,255,0.08) !important;">
                                            <span class="es-mono fw-bold text-white">
                                                <c:choose>
                                                    <c:when test="${item.free}">Free</c:when>
                                                    <c:otherwise>From ₹${item.minPrice}</c:otherwise>
                                                </c:choose>
                                            </span>
                                            <a href="${pageContext.request.contextPath}/event?id=${item.event.id}" class="es-btn es-btn-primary es-btn-sm">
                                                Book Tickets <i class="bi bi-arrow-right"></i>
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </article>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
