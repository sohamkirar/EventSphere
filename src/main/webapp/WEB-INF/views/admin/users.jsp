<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Management - EventSphere Admin</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-light">

    <!-- Top Navigation -->
    <nav class="navbar navbar-expand-lg navbar-custom">
        <div class="container">
            <a class="navbar-brand-logo" href="${pageContext.request.contextPath}/admin/dashboard">
                <i class="bi bi-shield-lock-fill text-danger"></i>
                <span>Event<b>Sphere</b> <small class="badge bg-danger-subtle text-danger ms-1 fs-6">Admin</small></span>
            </a>
            <div class="d-flex align-items-center gap-3">
                <div class="d-none d-md-block text-end">
                    <div class="fw-semibold text-dark small"><c:out value="${sessionScope.user.name}" /></div>
                    <div class="text-muted" style="font-size: 0.75rem;"><c:out value="${sessionScope.user.email}" /></div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm">
                    <i class="bi bi-box-arrow-right me-1"></i> Sign Out
                </a>
            </div>
        </div>
    </nav>

    <!-- Admin Navigation Bar -->
    <div class="bg-white border-bottom shadow-sm mb-4">
        <div class="container">
            <ul class="nav nav-pills py-2 gap-1">
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/dashboard">
                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link active bg-primary" href="${pageContext.request.contextPath}/admin/users">
                        <i class="bi bi-people-fill me-1"></i> Users
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/events">
                        <i class="bi bi-calendar-check-fill me-1"></i> Event Approvals
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/statistics">
                        <i class="bi bi-graph-up-arrow me-1"></i> Statistics
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/settings">
                        <i class="bi bi-gear-fill me-1"></i> System Settings
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-secondary" href="${pageContext.request.contextPath}/admin/activity">
                        <i class="bi bi-activity me-1"></i> Activity Logs
                    </a>
                </li>
            </ul>
        </div>
    </div>

    <!-- Main Content -->
    <main class="container mb-5">

        <!-- Alerts -->
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> <c:out value="${sessionScope.successMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("successMessage"); %>
        </c:if>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> <c:out value="${sessionScope.errorMessage}" />
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("errorMessage"); %>
        </c:if>

        <!-- Page Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold mb-1">User Management</h3>
                <p class="text-muted small mb-0">Maintain platform accounts, enforce role-based access, and oversee profile lifecycles.</p>
            </div>
            <div>
                <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addUserModal">
                    <i class="bi bi-person-plus-fill me-1"></i> Add New User
                </button>
            </div>
        </div>

        <!-- Users Table Card -->
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                <h6 class="fw-bold mb-0 text-dark">
                    <i class="bi bi-people me-2 text-primary"></i> Registered Platform Users (${users.size()})
                </h6>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-4">ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Role</th>
                                <th>Status</th>
                                <th>Created</th>
                                <th class="text-end pe-4">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${users}">
                                <tr>
                                    <td class="ps-4 text-muted fw-semibold">#${u.id}</td>
                                    <td>
                                        <div class="fw-bold text-dark"><c:out value="${u.name}" /></div>
                                    </td>
                                    <td>
                                        <span class="text-secondary"><c:out value="${u.email}" /></span>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.role == 'ADMIN'}">
                                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle">ADMIN</span>
                                            </c:when>
                                            <c:when test="${u.role == 'EVENT_ORGANIZER'}">
                                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle">ORGANIZER</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-info-subtle text-info border border-info-subtle">ATTENDEE</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.status == 'ACTIVE'}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle">ACTIVE</span>
                                            </c:when>
                                            <c:when test="${u.status == 'PENDING'}">
                                                <span class="badge bg-warning-subtle text-warning border border-warning-subtle">PENDING</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle">SUSPENDED</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="small text-muted">
                                        <c:out value="${u.createdAt}" />
                                    </td>
                                    <td class="text-end pe-4">
                                        <div class="btn-group btn-group-sm">
                                            <button type="button" class="btn btn-outline-secondary"
                                                    onclick="populateEditModal('${u.id}', '<c:out value="${u.name}" />', '<c:out value="${u.email}" />', '${u.role}', '${u.status}')"
                                                    data-bs-toggle="modal" data-bs-target="#editUserModal">
                                                <i class="bi bi-pencil-square"></i> Edit
                                            </button>
                                            <button type="button" class="btn btn-outline-danger"
                                                    onclick="confirmDelete('${u.id}', '<c:out value="${u.name}" />')"
                                                    data-bs-toggle="modal" data-bs-target="#deleteUserModal"
                                                    <c:if test="${u.id == sessionScope.user.id}">disabled title="Cannot delete current account"</c:if>>
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </main>

    <!-- Modal: Add New User -->
    <div class="modal fade" id="addUserModal" tabindex="-1" aria-labelledby="addUserModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold" id="addUserModalLabel"><i class="bi bi-person-plus text-primary me-2"></i>Add Platform User</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="addName" class="form-label small fw-semibold">Full Name</label>
                            <input type="text" class="form-control" id="addName" name="name" required placeholder="e.g. Priya Verma">
                        </div>
                        <div class="mb-3">
                            <label for="addEmail" class="form-label small fw-semibold">Email Address</label>
                            <input type="email" class="form-control" id="addEmail" name="email" required placeholder="user@eventsphere.edu">
                        </div>
                        <div class="mb-3">
                            <label for="addPassword" class="form-label small fw-semibold">Initial Password</label>
                            <input type="password" class="form-control" id="addPassword" name="password" required minlength="6" placeholder="Minimum 6 characters">
                        </div>
                        <div class="mb-3">
                            <label for="addRole" class="form-label small fw-semibold">Assigned Role</label>
                            <select class="form-select" id="addRole" name="role" required>
                                <option value="ATTENDEE" selected>ATTENDEE (Standard participant)</option>
                                <option value="EVENT_ORGANIZER">ORGANIZER (Event creator)</option>
                                <option value="ADMIN">ADMIN (System administrator)</option>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg me-1"></i>Create User</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Edit User -->
    <div class="modal fade" id="editUserModal" tabindex="-1" aria-labelledby="editUserModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" id="editId" name="id" value="">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold" id="editUserModalLabel"><i class="bi bi-pencil text-primary me-2"></i>Edit User</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="editName" class="form-label small fw-semibold">Full Name</label>
                            <input type="text" class="form-control" id="editName" name="name" required>
                        </div>
                        <div class="mb-3">
                            <label for="editEmail" class="form-label small fw-semibold">Email Address</label>
                            <input type="email" class="form-control" id="editEmail" name="email" required>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label for="editRole" class="form-label small fw-semibold">Role</label>
                                <select class="form-select" id="editRole" name="role" required>
                                    <option value="ATTENDEE">ATTENDEE</option>
                                    <option value="EVENT_ORGANIZER">ORGANIZER</option>
                                    <option value="ADMIN">ADMIN</option>
                                </select>
                            </div>
                            <div class="col-6">
                                <label for="editStatus" class="form-label small fw-semibold">Status</label>
                                <select class="form-select" id="editStatus" name="status" required>
                                    <option value="ACTIVE">ACTIVE</option>
                                    <option value="PENDING">PENDING</option>
                                    <option value="SUSPENDED">SUSPENDED</option>
                                </select>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="editNewPassword" class="form-label small fw-semibold">Reset Password <small class="text-muted fw-normal">(Leave blank to keep current)</small></label>
                            <input type="password" class="form-control" id="editNewPassword" name="newPassword" placeholder="Enter new password">
                        </div>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary"><i class="bi bi-save me-1"></i>Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal: Delete Confirmation -->
    <div class="modal fade" id="deleteUserModal" tabindex="-1" aria-labelledby="deleteUserModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-4 border-0 shadow">
                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" id="deleteId" name="id" value="">
                    <div class="modal-header border-bottom-0 pb-0">
                        <h5 class="modal-title fw-bold text-danger" id="deleteUserModalLabel"><i class="bi bi-exclamation-triangle-fill me-2"></i>Confirm Deletion</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body py-3">
                        <p class="mb-1">Are you sure you want to permanently delete the user account for <strong id="deleteUserName"></strong>?</p>
                        <p class="text-muted small mb-0">This operation cannot be undone. Associated audit history will record this action.</p>
                    </div>
                    <div class="modal-footer border-top-0 pt-0">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-danger"><i class="bi bi-trash-fill me-1"></i>Delete Permanently</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>

    <script>
        function populateEditModal(id, name, email, role, status) {
            document.getElementById('editId').value = id;
            document.getElementById('editName').value = name;
            document.getElementById('editEmail').value = email;
            document.getElementById('editRole').value = role;
            document.getElementById('editStatus').value = status;
            document.getElementById('editNewPassword').value = '';
        }

        function confirmDelete(id, name) {
            document.getElementById('deleteId').value = id;
            document.getElementById('deleteUserName').innerText = name;
        }
    </script>
</body>
</html>
