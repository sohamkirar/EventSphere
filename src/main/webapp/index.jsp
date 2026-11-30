<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="com.eventsphere.util.PublicCatalogHelper" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    PublicCatalogHelper.loadHomeData(request);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>EventSphere — Don't just watch. Be there.</title>
    <meta name="description" content="Discover concerts, sports, technology summits, and educational experiences. Book verified digital tickets on EventSphere.">
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content">
        <!-- 1. Cinematic Hero Section -->
        <section class="es-hero">
            <div class="es-hero-grid-bg" aria-hidden="true"></div>
            <div class="container position-relative">
                <div class="row align-items-center g-5">
                    <div class="col-lg-7">
                        <span class="es-eyebrow">
                            <i class="bi bi-stars"></i> Live Event Discovery &amp; Ticketing
                        </span>
                        <h1 class="es-hero-title">
                            Don't just watch.<br>
                            <span class="es-text-accent">Be there.</span>
                        </h1>
                        <p class="es-hero-subtitle mb-4">
                            From sold-out arena concerts and championship matches to AI summits and campus showcases—reserve verified digital passes in seconds.
                        </p>
                        <div class="d-flex flex-wrap gap-3">
                            <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-primary es-btn-lg">
                                <span>Explore Events</span>
                                <i class="bi bi-arrow-right"></i>
                            </a>
                            <c:choose>
                                <c:when test="${not empty sessionScope.user and sessionScope.user.role == 'EVENT_ORGANIZER'}">
                                    <a href="${pageContext.request.contextPath}/organizer/events?action=create" class="es-btn es-btn-glass es-btn-lg">
                                        <i class="bi bi-calendar-plus"></i>
                                        <span>Create Event</span>
                                    </a>
                                </c:when>
                                <c:otherwise>
                                    <a href="${pageContext.request.contextPath}/register?role=EVENT_ORGANIZER" class="es-btn es-btn-glass es-btn-lg">
                                        <i class="bi bi-calendar-plus"></i>
                                        <span>Create Event</span>
                                    </a>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- Live Database-Driven Platform Stats -->
                        <div class="es-hero-stats">
                            <div>
                                <div class="es-stat-num">${platformStats.approvedEvents}</div>
                                <div class="es-stat-label">Live Events</div>
                            </div>
                            <div>
                                <div class="es-stat-num">${platformStats.totalTicketsSold}</div>
                                <div class="es-stat-label">Tickets Claimed</div>
                            </div>
                            <div>
                                <div class="es-stat-num">${platformStats.totalAttendees}</div>
                                <div class="es-stat-label">Registered Attendees</div>
                            </div>
                        </div>
                    </div>

                    <!-- Immersive 3D Stage Ring (Reference 4 inspired) -->
                    <div class="col-lg-5">
                        <div class="es-stage-3d-wrap">
                            <div class="es-stage-floor" aria-hidden="true"></div>
                            <div class="es-stage-ring" data-es-tilt>
                                <div class="es-stage-panel es-stage-panel--back-l" aria-hidden="true">
                                    <span class="es-badge-cat align-self-start">ARENA</span>
                                    <div>
                                        <div class="small text-uppercase text-muted">Live Pass</div>
                                        <div class="fw-bold">Sports &amp; Finals</div>
                                    </div>
                                </div>
                                <div class="es-stage-panel es-stage-panel--back-r" aria-hidden="true">
                                    <span class="es-badge-cat align-self-start">SUMMIT</span>
                                    <div>
                                        <div class="small text-uppercase text-muted">Keynotes</div>
                                        <div class="fw-bold">Tech &amp; Education</div>
                                    </div>
                                </div>
                                <div class="es-stage-panel es-stage-panel--front">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <span class="es-badge-cat">
                                            <c:choose>
                                                <c:when test="${not empty nextFeaturedEvent}">
                                                    ${nextFeaturedEvent.categoryLabel}
                                                </c:when>
                                                <c:otherwise>FEATURED STAGE</c:otherwise>
                                            </c:choose>
                                        </span>
                                        <span class="es-status es-status--approved">LIVE</span>
                                    </div>

                                    <div class="my-auto py-3">
                                        <div class="small text-uppercase mb-1" style="color: #c4b5fd; letter-spacing: 0.1em;">
                                            Next Spotlight
                                        </div>
                                        <h4 class="es-display fw-bold text-white mb-2">
                                            <c:choose>
                                                <c:when test="${not empty nextFeaturedEvent}">
                                                    <c:out value="${nextFeaturedEvent.event.title}" />
                                                </c:when>
                                                <c:otherwise>Your Next Live Experience Awaits</c:otherwise>
                                            </c:choose>
                                        </h4>
                                        <div class="small" style="color: var(--es-text-muted);">
                                            <i class="bi bi-geo-alt-fill me-1 text-white"></i>
                                            <c:choose>
                                                <c:when test="${not empty nextFeaturedEvent}">
                                                    <c:out value="${nextFeaturedEvent.event.venue}" />
                                                </c:when>
                                                <c:otherwise>Verified Venues Nationwide</c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>

                                    <div class="d-flex justify-content-between align-items-center pt-3 border-top" style="border-color: rgba(255,255,255,0.12) !important;">
                                        <div>
                                            <div class="small" style="color: var(--es-text-muted);">Starting at</div>
                                            <div class="fw-bold fs-5 text-white">
                                                <c:choose>
                                                    <c:when test="${not empty nextFeaturedEvent and !nextFeaturedEvent.free}">
                                                        ₹${nextFeaturedEvent.minPrice}
                                                    </c:when>
                                                    <c:otherwise>Free / Open</c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>
                                        <c:choose>
                                            <c:when test="${not empty nextFeaturedEvent}">
                                                <a href="${pageContext.request.contextPath}/event?id=${nextFeaturedEvent.event.id}" class="es-btn es-btn-primary es-btn-sm">
                                                    Book Pass <i class="bi bi-arrow-up-right"></i>
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-primary es-btn-sm">
                                                    Browse <i class="bi bi-arrow-up-right"></i>
                                                </a>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 2. Real-Time Countdown + Animated 3D Featured Carousel (Reference 1) -->
        <section class="py-5 position-relative" aria-labelledby="featured-carousel-heading">
            <div class="container">
                <div class="text-center mb-4 es-reveal">
                    <span class="es-eyebrow mb-3"><i class="bi bi-clock-history"></i> Next Featured Drop</span>
                    <h2 id="featured-carousel-heading" class="es-display fw-bold display-6 text-white mb-2">
                        <c:choose>
                            <c:when test="${not empty nextFeaturedEvent}">
                                Countdown to <span class="es-text-accent"><c:out value="${nextFeaturedEvent.event.title}" /></span>
                            </c:when>
                            <c:otherwise>
                                Featured <span class="es-text-accent">Live Experiences</span>
                            </c:otherwise>
                        </c:choose>
                    </h2>

                    <c:if test="${not empty nextFeaturedEvent and not empty nextFeaturedEvent.isoDateTime}">
                        <div class="es-countdown-wrap mt-3" data-countdown="${nextFeaturedEvent.isoDateTime}" aria-live="polite">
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
                    </c:if>
                </div>

                <c:choose>
                    <c:when test="${not empty featuredEvents}">
                        <div id="esCarouselStage" class="es-carousel-stage" tabindex="0" aria-label="Featured events 3D carousel">
                            <button id="esCarouselPrev" type="button" class="es-carousel-nav-btn prev" aria-label="Previous event">
                                <i class="bi bi-chevron-left"></i>
                            </button>

                            <div class="es-carousel-track">
                                <c:forEach var="item" items="${featuredEvents}" varStatus="st">
                                    <c:if test="${st.index < 7}">
                                        <a href="${pageContext.request.contextPath}/event?id=${item.event.id}" class="es-carousel-card ${st.first ? 'is-active' : ''}">
                                            <div class="es-carousel-art es-carousel-art--${item.category}">
                                                <div class="es-date-pill">
                                                    <strong>${item.dayOfMonth}</strong>
                                                    <span>${item.monthShort}</span>
                                                </div>
                                                <span class="es-badge-cat">${item.categoryLabel}</span>
                                            </div>
                                            <div class="p-3 d-flex flex-column flex-grow-1 justify-content-between">
                                                <div>
                                                    <h5 class="es-display fw-bold text-white mb-1 text-truncate">
                                                        <c:out value="${item.event.title}" />
                                                    </h5>
                                                    <p class="small mb-2" style="color: var(--es-text-muted); display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                                                        <c:out value="${item.event.description}" />
                                                    </p>
                                                </div>
                                                <div class="d-flex justify-content-between align-items-center pt-2 border-top" style="border-color: rgba(255,255,255,0.08) !important;">
                                                    <span class="small text-truncate me-2" style="color: var(--es-text-soft);">
                                                        <i class="bi bi-geo-alt me-1"></i><c:out value="${item.event.venue}" />
                                                    </span>
                                                    <span class="fw-bold text-white es-mono small flex-shrink-0">
                                                        <c:choose>
                                                            <c:when test="${item.free}">FREE</c:when>
                                                            <c:otherwise>₹${item.minPrice}</c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                </div>
                                            </div>
                                        </a>
                                    </c:if>
                                </c:forEach>
                            </div>

                            <button id="esCarouselNext" type="button" class="es-carousel-nav-btn next" aria-label="Next event">
                                <i class="bi bi-chevron-right"></i>
                            </button>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="es-panel p-5 text-center mx-auto" style="max-width: 680px;">
                            <i class="bi bi-calendar2-event fs-1 es-text-accent d-block mb-3"></i>
                            <h4 class="es-display fw-bold text-white">No Approved Events Published Yet</h4>
                            <p class="small mb-4" style="color: var(--es-text-muted);">
                                Once organizers submit events and administrators approve them, they appear automatically in this live 3D showcase.
                            </p>
                            <a href="${pageContext.request.contextPath}/register?role=EVENT_ORGANIZER" class="es-btn es-btn-primary">
                                Create the First Event
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </section>

        <!-- 3. Marquee Strip (Reference 2) -->
        <div class="es-marquee" aria-hidden="true">
            <div class="es-marquee-track">
                <span class="es-marquee-item"><i class="bi bi-music-note-beamed text-info"></i> Concerts</span>
                <span class="es-marquee-item"><i class="bi bi-trophy-fill text-warning"></i> Sports</span>
                <span class="es-marquee-item"><i class="bi bi-cpu-fill text-primary"></i> Technology</span>
                <span class="es-marquee-item"><i class="bi bi-mortarboard-fill text-success"></i> Education</span>
                <span class="es-marquee-item"><i class="bi bi-patch-check-fill" style="color: var(--es-magenta);"></i> Verified Digital Passes</span>
                <span class="es-marquee-item"><i class="bi bi-lightning-charge-fill text-warning"></i> Instant Booking</span>
                <span class="es-marquee-item"><i class="bi bi-music-note-beamed text-info"></i> Concerts</span>
                <span class="es-marquee-item"><i class="bi bi-trophy-fill text-warning"></i> Sports</span>
                <span class="es-marquee-item"><i class="bi bi-cpu-fill text-primary"></i> Technology</span>
                <span class="es-marquee-item"><i class="bi bi-mortarboard-fill text-success"></i> Education</span>
                <span class="es-marquee-item"><i class="bi bi-patch-check-fill" style="color: var(--es-magenta);"></i> Verified Digital Passes</span>
                <span class="es-marquee-item"><i class="bi bi-lightning-charge-fill text-warning"></i> Instant Booking</span>
            </div>
        </div>

        <!-- 4. Event Category Cards -->
        <section class="py-5">
            <div class="container">
                <div class="d-flex flex-wrap justify-content-between align-items-end mb-4 es-reveal">
                    <div>
                        <h2 class="es-display fw-bold text-white mb-1">Explore by Category</h2>
                        <p class="small mb-0" style="color: var(--es-text-muted);">Curated verticals across live entertainment, athletics, innovation, and learning.</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-glass es-btn-sm">
                        All Categories <i class="bi bi-arrow-up-right"></i>
                    </a>
                </div>

                <div class="row g-4 es-reveal">
                    <div class="col-sm-6 col-lg-3">
                        <a href="${pageContext.request.contextPath}/events?category=CONCERT" class="es-category-card">
                            <div class="es-category-icon"><i class="bi bi-music-note-beamed"></i></div>
                            <div class="mt-4">
                                <h5 class="es-display fw-bold mb-1">Concerts</h5>
                                <p class="small mb-0" style="color: var(--es-text-muted);">Live music, festivals &amp; acoustic nights</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-sm-6 col-lg-3">
                        <a href="${pageContext.request.contextPath}/events?category=SPORTS" class="es-category-card">
                            <div class="es-category-icon"><i class="bi bi-trophy-fill"></i></div>
                            <div class="mt-4">
                                <h5 class="es-display fw-bold mb-1">Sports</h5>
                                <p class="small mb-0" style="color: var(--es-text-muted);">Championships, arena finals &amp; leagues</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-sm-6 col-lg-3">
                        <a href="${pageContext.request.contextPath}/events?category=TECHNOLOGY" class="es-category-card">
                            <div class="es-category-icon"><i class="bi bi-cpu-fill"></i></div>
                            <div class="mt-4">
                                <h5 class="es-display fw-bold mb-1">Technology</h5>
                                <p class="small mb-0" style="color: var(--es-text-muted);">AI summits, hackathons &amp; developer expos</p>
                            </div>
                        </a>
                    </div>
                    <div class="col-sm-6 col-lg-3">
                        <a href="${pageContext.request.contextPath}/events?category=EDUCATION" class="es-category-card">
                            <div class="es-category-icon"><i class="bi bi-mortarboard-fill"></i></div>
                            <div class="mt-4">
                                <h5 class="es-display fw-bold mb-1">Education</h5>
                                <p class="small mb-0" style="color: var(--es-text-muted);">Workshops, seminars &amp; campus keynotes</p>
                            </div>
                        </a>
                    </div>
                </div>
            </div>
        </section>

        <!-- 5. Trending Events Section -->
        <c:if test="${not empty trendingEvents}">
            <section class="py-5">
                <div class="container">
                    <div class="d-flex flex-wrap justify-content-between align-items-end mb-4 es-reveal">
                        <div>
                            <h2 class="es-display fw-bold text-white mb-1">Trending Events</h2>
                            <p class="small mb-0" style="color: var(--es-text-muted);">Most claimed passes across the EventSphere catalog right now.</p>
                        </div>
                        <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-glass es-btn-sm">
                            View All <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>

                    <div class="row g-4 es-reveal">
                        <c:forEach var="item" items="${trendingEvents}" varStatus="st">
                            <c:if test="${st.index < 3}">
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
                                                <p class="small mb-3" style="color: var(--es-text-muted); display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                                                    <c:out value="${item.event.description}" />
                                                </p>
                                            </div>
                                            <div>
                                                <div class="small mb-3" style="color: var(--es-text-soft);">
                                                    <div><i class="bi bi-calendar3 me-2" style="color: #c084fc;"></i>${item.event.date} <c:if test="${not empty item.event.time}">&bull; ${item.event.time}</c:if></div>
                                                    <div><i class="bi bi-geo-alt-fill me-2" style="color: #c084fc;"></i><c:out value="${item.event.venue}" /></div>
                                                </div>
                                                <div class="d-flex justify-content-between align-items-center pt-3 border-top" style="border-color: rgba(255,255,255,0.08) !important;">
                                                    <div class="es-mono fw-bold text-white">
                                                        <c:choose>
                                                            <c:when test="${item.free}">Free</c:when>
                                                            <c:otherwise>₹${item.minPrice}</c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <a href="${pageContext.request.contextPath}/event?id=${item.event.id}" class="es-btn es-btn-primary es-btn-sm">
                                                        Get Tickets
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </article>
                                </div>
                            </c:if>
                        </c:forEach>
                    </div>
                </div>
            </section>
        </c:if>

        <!-- 6. Animated Digital Ticket Showcase (Reference 3 inspired) -->
        <section class="py-5">
            <div class="container">
                <div class="es-panel-glass p-4 p-lg-5 es-reveal">
                    <div class="row align-items-center g-5">
                        <div class="col-lg-6">
                            <span class="es-eyebrow mb-3"><i class="bi bi-qr-code"></i> Instant Digital Pass</span>
                            <h2 class="es-display fw-bold display-5 text-white mb-3">
                                Get Your Ticket.<br>
                                <span class="es-text-accent">Your Night Awaits.</span>
                            </h2>
                            <p class="mb-4" style="color: var(--es-text-soft); line-height: 1.7;">
                                Every reservation on EventSphere issues a verified, tamper-evident transaction pass directly to your Attendee Portal—complete with tier details, venue check-in code, and instant status updates.
                            </p>
                            <div class="d-flex flex-wrap gap-3">
                                <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-primary">
                                    Book Your Ticket <i class="bi bi-arrow-right"></i>
                                </a>
                                <a href="${pageContext.request.contextPath}/register" class="es-btn es-btn-glass">
                                    Create Free Account
                                </a>
                            </div>
                        </div>
                        <div class="col-lg-6 d-flex justify-content-center" style="perspective: 1000px;">
                            <div class="es-ticket-stub w-100" style="max-width: 390px;" data-es-tilt>
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <span class="es-brand fs-6">
                                        <span class="es-brand-mark" style="width: 26px; height: 26px;">
                                            <i class="bi bi-ticket-perforated-fill text-white" style="font-size: 0.75rem;"></i>
                                        </span>
                                        <span>EventSphere Pass</span>
                                    </span>
                                    <span class="es-status es-status--approved">VERIFIED</span>
                                </div>
                                <h4 class="es-display fw-bold mb-1">
                                    <c:choose>
                                        <c:when test="${not empty nextFeaturedEvent}">
                                            <c:out value="${nextFeaturedEvent.event.title}" />
                                        </c:when>
                                        <c:otherwise>VIP All-Access Pass</c:otherwise>
                                    </c:choose>
                                </h4>
                                <div class="small mb-2" style="color: #d8b4fe;">
                                    <c:choose>
                                        <c:when test="${not empty nextFeaturedEvent}">
                                            <c:out value="${nextFeaturedEvent.event.venue}" /> &bull; ${nextFeaturedEvent.event.date}
                                        </c:when>
                                        <c:otherwise>LIVE &bull; EXPERIENCE &bull; FEEL</c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="es-ticket-divider"></div>

                                <div class="d-flex justify-content-between align-items-end">
                                    <div>
                                        <div class="small text-uppercase" style="color: var(--es-text-muted); font-size: 0.68rem; letter-spacing: 0.1em;">
                                            ADMIT ONE &bull; DIGITAL ENTRY
                                        </div>
                                        <!-- Clean SVG Barcode -->
                                        <svg width="160" height="32" viewBox="0 0 160 32" fill="none" class="mt-2" aria-hidden="true">
                                            <rect x="0" y="0" width="4" height="32" fill="white" fill-opacity="0.85"/>
                                            <rect x="7" y="0" width="2" height="32" fill="white" fill-opacity="0.65"/>
                                            <rect x="12" y="0" width="6" height="32" fill="white" fill-opacity="0.9"/>
                                            <rect x="21" y="0" width="2" height="32" fill="white" fill-opacity="0.7"/>
                                            <rect x="26" y="0" width="5" height="32" fill="white" fill-opacity="0.85"/>
                                            <rect x="34" y="0" width="3" height="32" fill="white" fill-opacity="0.6"/>
                                            <rect x="41" y="0" width="7" height="32" fill="white" fill-opacity="0.9"/>
                                            <rect x="52" y="0" width="2" height="32" fill="white" fill-opacity="0.7"/>
                                            <rect x="58" y="0" width="4" height="32" fill="white" fill-opacity="0.85"/>
                                            <rect x="66" y="0" width="6" height="32" fill="white" fill-opacity="0.9"/>
                                            <rect x="76" y="0" width="3" height="32" fill="white" fill-opacity="0.65"/>
                                            <rect x="83" y="0" width="5" height="32" fill="white" fill-opacity="0.85"/>
                                            <rect x="92" y="0" width="2" height="32" fill="white" fill-opacity="0.7"/>
                                            <rect x="98" y="0" width="6" height="32" fill="white" fill-opacity="0.9"/>
                                            <rect x="108" y="0" width="4" height="32" fill="white" fill-opacity="0.75"/>
                                            <rect x="116" y="0" width="2" height="32" fill="white" fill-opacity="0.6"/>
                                            <rect x="122" y="0" width="7" height="32" fill="white" fill-opacity="0.9"/>
                                            <rect x="133" y="0" width="3" height="32" fill="white" fill-opacity="0.75"/>
                                            <rect x="140" y="0" width="5" height="32" fill="white" fill-opacity="0.85"/>
                                            <rect x="149" y="0" width="3" height="32" fill="white" fill-opacity="0.7"/>
                                        </svg>
                                    </div>
                                    <div class="text-end">
                                        <div class="es-display fw-bold fs-3 text-white">
                                            <c:choose>
                                                <c:when test="${not empty nextFeaturedEvent and !nextFeaturedEvent.free}">
                                                    ₹${nextFeaturedEvent.minPrice}
                                                </c:when>
                                                <c:otherwise>FREE</c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 7. Upcoming & Category Highlights -->
        <c:if test="${not empty upcomingEvents}">
            <section class="py-5">
                <div class="container">
                    <div class="d-flex flex-wrap justify-content-between align-items-end mb-4 es-reveal">
                        <div>
                            <h2 class="es-display fw-bold text-white mb-1">Upcoming Events</h2>
                            <p class="small mb-0" style="color: var(--es-text-muted);">Live schedule synchronized directly from our PostgreSQL catalog.</p>
                        </div>
                        <a href="${pageContext.request.contextPath}/events" class="es-btn es-btn-glass es-btn-sm">
                            Explore Full Schedule <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>

                    <div class="row g-4 es-reveal">
                        <c:forEach var="item" items="${upcomingEvents}" varStatus="st">
                            <c:if test="${st.index < 6}">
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
                                                <p class="small mb-3" style="color: var(--es-text-muted); display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;">
                                                    <c:out value="${item.event.description}" />
                                                </p>
                                            </div>
                                            <div>
                                                <div class="small mb-3" style="color: var(--es-text-soft);">
                                                    <div><i class="bi bi-geo-alt-fill me-2" style="color: #c084fc;"></i><c:out value="${item.event.venue}" /></div>
                                                    <div><i class="bi bi-ticket-perforated me-2" style="color: #c084fc;"></i>${item.totalAvailable} passes available</div>
                                                </div>
                                                <div class="d-flex justify-content-between align-items-center pt-3 border-top" style="border-color: rgba(255,255,255,0.08) !important;">
                                                    <span class="es-mono fw-bold text-white">
                                                        <c:choose>
                                                            <c:when test="${item.free}">Free</c:when>
                                                            <c:otherwise>₹${item.minPrice}</c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <a href="${pageContext.request.contextPath}/event?id=${item.event.id}" class="es-btn es-btn-glass es-btn-sm">
                                                        View Details
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </article>
                                </div>
                            </c:if>
                        </c:forEach>
                    </div>
                </div>
            </section>
        </c:if>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
