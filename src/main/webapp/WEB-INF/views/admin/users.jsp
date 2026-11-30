<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTab" value="users" />
<c:set var="adminPageTitle" value="User & Role Management" />
<!DOCTYPE html>
<html lang="en">
<head>
    <title>User Management — EventSphere Admin</title>
    <%@ include file="/WEB-INF/views/fragments/head.jspf" %>
</head>
<body class="es-body">

    <%@ include file="/WEB-INF/views/fragments/navbar.jspf" %>

    <main id="main-content" class="container py-5">
        <%@ include file="/WEB-INF/views/fragments/admin-nav.jspf" %>

        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <p class="small mb-0" style="color: var(--es-text-muted);">
                Maintain platform accounts, enforce role-based access, and manage account lifecycles.
            </p>
            <button type="button" class="es-btn es-btn-primary es-btn-sm" data-bs-toggle="modal" data-bs-target="#addUserModal">
                <i class="bi bi-person-plus-fill"></i> Add New User
            </button>
        </div>

        <div class="es-panel p-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 class="es-display fw-bold text-white mb-0">Registered Users (${users.size()})</h5>
            </div>

            <div class="table-responsive es-table-wrap">
                <table class="table table-hover align-middle mb-0 small">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th>Status</th>
                            <th class="text-end">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="u" items="${users}">
                            <tr>
                                <td class="es-mono">#${u.id}</td>
                                <td class="fw-bold text-white"><c:out value="${u.name}" /></td>
                                <td><c:out value="${u.email}" /></td>
                                <td><span class="es-status es-status--info"><c:out value="${u.role.displayName}" /></span></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.status == 'ACTIVE'}"><span class="es-status es-status--approved">ACTIVE</span></c:when>
                                        <c:when test="${u.status == 'SUSPENDED'}"><span class="es-status es-status--rejected">SUSPENDED</span></c:when>
                                        <c:otherwise><span class="es-status es-status--pending">${u.status}</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="text-end">
                                    <div class="d-inline-flex gap-2">
                                        <button type="button" class="es-btn es-btn-glass es-btn-sm"
                                                onclick="populateEditUser('${u.id}', '<c:out value="${u.name}" />', '<c:out value="${u.email}" />', '${u.role}', '${u.status}')"
                                                data-bs-toggle="modal" data-bs-target="#editUserModal">
                                            <i class="bi bi-pencil"></i> Edit
                                        </button>
                                        <c:if test="${sessionScope.user.id != u.id}">
                                            <button type="button" class="es-btn es-btn-danger-glass es-btn-sm"
                                                    onclick="populateDeleteUser('${u.id}', '<c:out value="${u.email}" />')"
                                                    data-bs-toggle="modal" data-bs-target="#deleteUserModal">
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </c:if>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

    <!-- Add User Modal -->
    <div class="modal fade" id="addUserModal" tabindex="-1" aria-labelledby="addUserModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-white" id="addUserModalLabel">Add New User</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Full Name</label>
                            <input type="text" class="form-control" name="name" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Email</label>
                            <input type="email" class="form-control" name="email" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Password</label>
                            <input type="password" class="form-control" name="password" required>
                        </div>
                        <div class="mb-0">
                            <label class="form-label small fw-semibold">Role</label>
                            <select class="form-select" name="role" required>
                                <c:forEach var="r" items="${roles}">
                                    <option value="${r}">${r.displayName}</option>
                                </c:forEach>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">Create User</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Edit User Modal -->
    <div class="modal fade" id="editUserModal" tabindex="-1" aria-labelledby="editUserModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" id="editUserId" name="id" value="">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-white" id="editUserModalLabel">Edit User</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Full Name</label>
                            <input type="text" class="form-control" id="editUserName" name="name" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Email</label>
                            <input type="email" class="form-control" id="editUserEmail" name="email" required>
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold">Role</label>
                                <select class="form-select" id="editUserRole" name="role">
                                    <c:forEach var="r" items="${roles}">
                                        <option value="${r}">${r.displayName}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold">Status</label>
                                <select class="form-select" id="editUserStatus" name="status">
                                    <c:forEach var="s" items="${statuses}">
                                        <option value="${s}">${s}</option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                        <div class="mb-0">
                            <label class="form-label small fw-semibold">New Password (optional)</label>
                            <input type="password" class="form-control" name="newPassword" placeholder="Leave blank to keep current">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-primary es-btn-sm">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Delete User Modal -->
    <div class="modal fade" id="deleteUserModal" tabindex="-1" aria-labelledby="deleteUserModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" id="deleteUserId" name="id" value="">
                    <div class="modal-header">
                        <h5 class="modal-title es-display fw-bold text-danger" id="deleteUserModalLabel">Delete User</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-0">Are you sure you want to delete <strong id="deleteUserEmail"></strong>?</p>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="es-btn es-btn-glass es-btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="es-btn es-btn-danger-glass es-btn-sm">Delete User</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
    <script>
        function populateEditUser(id, name, email, role, status) {
            document.getElementById('editUserId').value = id;
            document.getElementById('editUserName').value = name;
            document.getElementById('editUserEmail').value = email;
            document.getElementById('editUserRole').value = role;
            document.getElementById('editUserStatus').value = status;
        }
        function populateDeleteUser(id, email) {
            document.getElementById('deleteUserId').value = id;
            document.getElementById('deleteUserEmail').innerText = email;
        }
    </script>
</body>
</html>
