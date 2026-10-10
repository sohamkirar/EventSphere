package com.eventsphere.servlet;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.dao.UserDAO;
import com.eventsphere.dao.UserDAOImpl;
import com.eventsphere.model.Role;
import com.eventsphere.model.User;
import com.eventsphere.model.UserStatus;
import com.eventsphere.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Optional;

/**
 * Controller managing Admin User Management (browse, create, update, delete, role assignment).
 */
@WebServlet(name = "AdminUserServlet", urlPatterns = {"/admin/users"})
public class AdminUserServlet extends HttpServlet {

    private final UserDAO userDAO;
    private final ActivityLogDAO activityLogDAO;

    public AdminUserServlet() {
        this.userDAO = new UserDAOImpl();
        this.activityLogDAO = new ActivityLogDAOImpl();
    }

    public AdminUserServlet(UserDAO userDAO, ActivityLogDAO activityLogDAO) {
        this.userDAO = userDAO;
        this.activityLogDAO = activityLogDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if ("edit".equalsIgnoreCase(action)) {
            String idParam = request.getParameter("id");
            if (idParam != null && !idParam.isEmpty()) {
                try {
                    Long userId = Long.parseLong(idParam);
                    Optional<User> editUserOpt = userDAO.findById(userId);
                    editUserOpt.ifPresent(u -> request.setAttribute("editUser", u));
                } catch (NumberFormatException ignored) {}
            }
        }

        List<User> users = userDAO.findAll();
        request.setAttribute("users", users);
        request.setAttribute("roles", Role.values());
        request.setAttribute("statuses", UserStatus.values());

        request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        HttpSession session = request.getSession(false);
        User currentAdmin = (session != null) ? (User) session.getAttribute("user") : null;
        Long adminId = (currentAdmin != null) ? currentAdmin.getId() : null;

        if ("add".equalsIgnoreCase(action)) {
            handleAddUser(request, response, adminId);
        } else if ("edit".equalsIgnoreCase(action)) {
            handleEditUser(request, response, adminId);
        } else if ("delete".equalsIgnoreCase(action)) {
            handleDeleteUser(request, response, adminId);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/users");
        }
    }

    private void handleAddUser(HttpServletRequest request, HttpServletResponse response, Long adminId)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String roleStr = request.getParameter("role");

        // Validations
        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            roleStr == null || roleStr.trim().isEmpty()) {

            request.getSession().setAttribute("errorMessage", "All fields are required to register a user.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        String normalizedEmail = email.trim().toLowerCase();
        if (!normalizedEmail.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            request.getSession().setAttribute("errorMessage", "Invalid email format entered.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        if (userDAO.existsByEmailAndNotId(normalizedEmail, null)) {
            request.getSession().setAttribute("errorMessage", "A user with email '" + normalizedEmail + "' already exists.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        Role role;
        try {
            role = Role.fromString(roleStr);
        } catch (IllegalArgumentException e) {
            request.getSession().setAttribute("errorMessage", "Invalid role selected.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        String hashedPassword = PasswordUtil.hashPassword(password.trim());
        User newUser = new User(null, name.trim(), normalizedEmail, hashedPassword, role, UserStatus.ACTIVE);
        userDAO.save(newUser);

        activityLogDAO.log(adminId, "USER_CREATED", "Admin created new user " + normalizedEmail + " with role " + role);
        request.getSession().setAttribute("successMessage", "User '" + name.trim() + "' created successfully.");
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }

    private void handleEditUser(HttpServletRequest request, HttpServletResponse response, Long adminId)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String roleStr = request.getParameter("role");
        String statusStr = request.getParameter("status");
        String newPassword = request.getParameter("newPassword");

        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        Long userId;
        try {
            userId = Long.parseLong(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        Optional<User> existingUserOpt = userDAO.findById(userId);
        if (existingUserOpt.isEmpty()) {
            request.getSession().setAttribute("errorMessage", "User not found.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        User existingUser = existingUserOpt.get();
        String normalizedEmail = email != null ? email.trim().toLowerCase() : existingUser.getEmail();

        if (userDAO.existsByEmailAndNotId(normalizedEmail, userId)) {
            request.getSession().setAttribute("errorMessage", "Email '" + normalizedEmail + "' is already in use by another account.");
            response.sendRedirect(request.getContextPath() + "/admin/users?action=edit&id=" + userId);
            return;
        }

        if (name != null && !name.trim().isEmpty()) {
            existingUser.setName(name.trim());
        }
        existingUser.setEmail(normalizedEmail);

        if (roleStr != null && !roleStr.trim().isEmpty()) {
            existingUser.setRole(Role.fromString(roleStr));
        }

        if (statusStr != null && !statusStr.trim().isEmpty()) {
            existingUser.setStatus(UserStatus.fromString(statusStr));
        }

        userDAO.update(existingUser);

        if (newPassword != null && !newPassword.trim().isEmpty()) {
            String hashed = PasswordUtil.hashPassword(newPassword.trim());
            userDAO.updatePassword(userId, hashed);
        }

        activityLogDAO.log(adminId, "USER_UPDATED", "Admin updated details for user ID " + userId + " (" + normalizedEmail + ")");
        request.getSession().setAttribute("successMessage", "User updated successfully.");
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }

    private void handleDeleteUser(HttpServletRequest request, HttpServletResponse response, Long adminId)
            throws IOException {

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        Long userId;
        try {
            userId = Long.parseLong(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        // Safety prevention: Admin cannot delete their own account
        if (adminId != null && adminId.equals(userId)) {
            request.getSession().setAttribute("errorMessage", "You cannot delete your own active administrator account.");
            response.sendRedirect(request.getContextPath() + "/admin/users");
            return;
        }

        Optional<User> userToDelete = userDAO.findById(userId);
        userDAO.deleteById(userId);

        String deletedInfo = userToDelete.map(User::getEmail).orElse("ID: " + userId);
        activityLogDAO.log(adminId, "USER_DELETED", "Admin deleted user: " + deletedInfo);
        request.getSession().setAttribute("successMessage", "User deleted successfully.");
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }
}
