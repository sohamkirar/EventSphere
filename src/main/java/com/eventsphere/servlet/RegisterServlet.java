package com.eventsphere.servlet;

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

/**
 * Servlet handling public user self-registration for Attendees and Event Organizers.
 */
@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO;

    public RegisterServlet() {
        this.userDAO = new UserDAOImpl();
    }

    public RegisterServlet(UserDAO userDAO) {
        this.userDAO = userDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession existingSession = request.getSession(false);
        if (existingSession != null && existingSession.getAttribute("user") != null) {
            User currentUser = (User) existingSession.getAttribute("user");
            response.sendRedirect(request.getContextPath() + currentUser.getRole().getDashboardUrl());
            return;
        }

        request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String roleParam = request.getParameter("role");

        request.setAttribute("name", name != null ? name.trim() : "");
        request.setAttribute("email", email != null ? email.trim() : "");
        request.setAttribute("selectedRole", roleParam != null ? roleParam.trim() : "ATTENDEE");

        if (name == null || name.trim().isEmpty()
                || email == null || email.trim().isEmpty()
                || password == null || password.isEmpty()) {
            request.setAttribute("errorMessage", "Full name, email, and password are required.");
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        String normalizedEmail = email.trim().toLowerCase();
        if (!normalizedEmail.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            request.setAttribute("errorMessage", "Please enter a valid email address.");
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        if (password.length() < 6) {
            request.setAttribute("errorMessage", "Password must be at least 6 characters long.");
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        if (confirmPassword != null && !password.equals(confirmPassword)) {
            request.setAttribute("errorMessage", "Passwords do not match.");
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        Role role = Role.ATTENDEE;
        if ("EVENT_ORGANIZER".equalsIgnoreCase(roleParam)) {
            role = Role.EVENT_ORGANIZER;
        }

        try {
            if (userDAO.existsByEmailAndNotId(normalizedEmail, null)) {
                request.setAttribute("errorMessage", "An account with this email already exists.");
                request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
                return;
            }

            String hashed = PasswordUtil.hashPassword(password);
            User newUser = new User(null, name.trim(), normalizedEmail, hashed, role, UserStatus.ACTIVE);
            User saved = userDAO.save(newUser);

            try {
                new ActivityLogDAOImpl().log(saved.getId(), "USER_REGISTERED",
                        "New " + role.name() + " self-registered: " + normalizedEmail);
            } catch (Exception ignored) {
            }

            response.sendRedirect(request.getContextPath() + "/login?registered=true");
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Unable to complete registration right now. Please try again.");
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
        }
    }
}
