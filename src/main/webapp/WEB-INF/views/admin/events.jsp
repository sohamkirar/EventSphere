<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTab" value="events" />
<c:set var="adminPageTitle" value="Event Verification & Approvals" />
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Event Approvals — EventSphere Admin</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <%@ include file="/WEB-INF/views/fragments/admin-nav.jspf" %>

        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <p class="small mb-0" style="color: var(--es-text-muted);">
                Review organizer event submissions and approve them for public catalog publication.
            </p>
            <div class="es-portal-nav">
                <a href="${pageContext.request.contextPath}/admin/events?filter=ALL" class="es-portal-nav-link ${selectedFilter == 'ALL' ? 'active' : ''}">All</a>
                <a href="${pageContext.request.contextPath}/admin/events?filter=PENDING" class="es-portal-nav-link ${selectedFilter == 'PENDING' ? 'active' : ''}">Pending</a>
                <a href="${pageContext.request.contextPath}/admin/events?filter=APPROVED" class="es-portal-nav-link ${selectedFilter == 'APPROVED' ? 'active' : ''}">Approved</a>
                <a href="${pageContext.request.contextPath}/admin/events?filter=REJECTED" class="es-portal-nav-link ${selectedFilter == 'REJECTED' ? 'active' : ''}">Rejected</a>
            </div>
        </div>

        <div class="es-panel p-4">
            <c:choose>
                <c:when test="${empty events}">
                    <div class="p-4 text-center small" style="color: var(--es-text-muted);">No events match the selected filter.</div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive es-table-wrap">
                        <table class="table table-hover align-middle mb-0 small">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Title</th>
                                    <th>Date &amp; Time</th>
                                    <th>Venue</th>
                                    <th>Organizer</th>
                                    <th>Status</th>
                                    <th class="text-end">Decision</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="ev" items="${events}">
                                    <tr>
                                        <td class="es-mono">#${ev.id}</td>
                                        <td class="fw-bold text-white"><c:out value="${ev.title}" /></td>
                                        <td class="es-mono">${ev.date} <c:if test="${not empty ev.time}">&bull; ${ev.time}</c:if></td>
                                        <td><c:out value="${ev.venue}" /></td>
                                        <td><c:out value="${ev.organizerName}" /></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${ev.status == 'APPROVED'}"><span class="es-status es-status--approved">APPROVED</span></c:when>
                                                <c:when test="${ev.status == 'PENDING'}"><span class="es-status es-status--pending">PENDING</span></c:when>
                                                <c:when test="${ev.status == 'REJECTED'}"><span class="es-status es-status--rejected">REJECTED</span></c:when>
                                                <c:otherwise><span class="es-status es-status--info">${ev.status}</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex gap-2">
                                                <c:if test="${ev.status != 'APPROVED'}">
                                                    <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                        <input type="hidden" name="eventId" value="${ev.id}">
                                                        <input type="hidden" name="action" value="approve">
                                                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">
                                                            <i class="bi bi-check-lg"></i> Approve
                                                        </button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${ev.status != 'REJECTED'}">
                                                    <form action="${pageContext.request.contextPath}/admin/events" method="post" class="d-inline">
                                                        <input type="hidden" name="eventId" value="${ev.id}">
                                                        <input type="hidden" name="action" value="reject">
                                                        <button type="submit" class="es-btn es-btn-danger-glass es-btn-sm">
                                                            <i class="bi bi-x-lg"></i> Reject
                                                        </button>
                                                    </form>
                                                </c:if>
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
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
