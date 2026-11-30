<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTab" value="activity" />
<c:set var="adminPageTitle" value="System Activity & Audit Logs" />
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Activity Logs — EventSphere Admin</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <%@ include file="/WEB-INF/views/fragments/admin-nav.jspf" %>

        <div class="es-panel p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <h5 class="es-display fw-bold text-white mb-0">
                    Audit Log Stream (Page ${currentPage} of ${totalPages})
                </h5>
                <span class="es-status es-status--info">${totalLogs} Total Events Logged</span>
            </div>

            <c:choose>
                <c:when test="${empty logs}">
                    <div class="p-4 text-center small" style="color: var(--es-text-muted);">No activity logs recorded yet.</div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive es-table-wrap mb-4">
                        <table class="table table-hover align-middle mb-0 small">
                            <thead>
                                <tr>
                                    <th>Log ID</th>
                                    <th>Timestamp</th>
                                    <th>Actor</th>
                                    <th>Action</th>
                                    <th>Details</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="l" items="${logs}">
                                    <tr>
                                        <td class="es-mono">#${l.id}</td>
                                        <td class="es-mono">${l.createdAt}</td>
                                        <td><c:out value="${empty l.userName ? 'System' : l.userName}" /></td>
                                        <td><span class="es-status es-status--info"><c:out value="${l.action}" /></span></td>
                                        <td><c:out value="${l.description}" /></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>

                    <c:if test="${totalPages > 1}">
                        <div class="d-flex justify-content-between align-items-center">
                            <c:if test="${currentPage > 1}">
                                <a href="${pageContext.request.contextPath}/admin/activity?page=${currentPage - 1}&size=${pageSize}" class="es-btn es-btn-glass es-btn-sm">
                                    <i class="bi bi-chevron-left"></i> Previous
                                </a>
                            </c:if>
                            <span class="small es-mono" style="color: var(--es-text-muted);">Page ${currentPage} / ${totalPages}</span>
                            <c:if test="${currentPage < totalPages}">
                                <a href="${pageContext.request.contextPath}/admin/activity?page=${currentPage + 1}&size=${pageSize}" class="es-btn es-btn-glass es-btn-sm">
                                    Next <i class="bi bi-chevron-right"></i>
                                </a>
                            </c:if>
                        </div>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
