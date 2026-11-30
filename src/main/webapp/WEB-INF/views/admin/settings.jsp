<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTab" value="settings" />
<c:set var="adminPageTitle" value="System Settings" />
<!DOCTYPE html>
<html lang="en">
<head>
    <title>System Settings — EventSphere Admin</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <%@ include file="/WEB-INF/views/fragments/admin-nav.jspf" %>

        <form action="${pageContext.request.contextPath}/admin/settings" method="post">
            <div class="es-panel p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="es-display fw-bold text-white mb-0">Global System Parameters</h5>
                    <span class="es-status es-status--info">Live Database Config</span>
                </div>

                <div class="table-responsive es-table-wrap mb-4">
                    <table class="table table-hover align-middle mb-0 small">
                        <thead>
                            <tr>
                                <th>Key</th>
                                <th>Value</th>
                                <th>Description</th>
                                <th class="text-end">Updated</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="set" items="${settings}">
                                <tr>
                                    <td class="es-mono fw-bold text-white"><c:out value="${set.settingKey}" /></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${set.settingValue == 'true' or set.settingValue == 'false'}">
                                                <select class="form-select form-select-sm" name="setting_${set.settingKey}">
                                                    <option value="true" ${set.settingValue == 'true' ? 'selected' : ''}>true</option>
                                                    <option value="false" ${set.settingValue == 'false' ? 'selected' : ''}>false</option>
                                                </select>
                                            </c:when>
                                            <c:otherwise>
                                                <input type="text" class="form-control form-control-sm"
                                                       name="setting_${set.settingKey}"
                                                       value="<c:out value='${set.settingValue}' />">
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td style="color: var(--es-text-muted);"><c:out value="${set.description}" /></td>
                                    <td class="text-end es-mono" style="color: var(--es-text-muted);">${set.updatedAt}</td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <div class="d-flex justify-content-end">
                    <button type="submit" class="es-btn es-btn-primary">
                        <i class="bi bi-save"></i> Save System Settings
                    </button>
                </div>
            </div>
        </form>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
