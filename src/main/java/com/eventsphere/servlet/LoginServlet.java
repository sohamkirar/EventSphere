package com.eventsphere.servlet;

import com.eventsphere.exception.AuthenticationException;
import com.eventsphere.model.User;
import com.eventsphere.service.AuthService;
import com.eventsphere.service.AuthServiceImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Servlet handling user login requests, credential verification, and role-based redirects.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final AuthService authService;

    public LoginServlet() {
        this.authService = new AuthServiceImpl();
    }

    public LoginServlet(AuthService authService) {
        this.authService = authService;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // If user already logged in, redirect directly to their respective dashboard
        HttpSession existingSession = request.getSession(false);
        if (existingSession != null && existingSession.getAttribute("user") != null) {
            User currentUser = (User) existingSession.getAttribute("user");
            response.sendRedirect(request.getContextPath() + currentUser.getRole().getDashboardUrl());
            return;
        }

        // Render login page
        request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {
            User authenticatedUser = authService.login(email, password);

            // Prevent session fixation attack: invalidate existing session and establish a clean one
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }

            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("user", authenticatedUser);
            newSession.setAttribute("userId", authenticatedUser.getId());
            newSession.setAttribute("userName", authenticatedUser.getName());
            newSession.setAttribute("userEmail", authenticatedUser.getEmail());
            newSession.setAttribute("userRole", authenticatedUser.getRole().name());

            // Audit log login action
            try {
                com.eventsphere.dao.ActivityLogDAO logDAO = new com.eventsphere.dao.ActivityLogDAOImpl();
                logDAO.log(authenticatedUser.getId(), "USER_LOGIN", "User " + authenticatedUser.getEmail() + " signed in successfully.");
            } catch (Exception ignored) {}

            // Role-based redirection: ADMIN -> /admin/dashboard, ORGANIZER -> /organizer/dashboard, ATTENDEE -> /attendee/dashboard
            String redirectUrl = request.getContextPath() + authenticatedUser.getRole().getDashboardUrl();
            response.sendRedirect(redirectUrl);

        } catch (AuthenticationException e) {
            // Remain on login page and present error feedback
            request.setAttribute("errorMessage", e.getMessage());
            request.setAttribute("email", email != null ? email.trim() : "");
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("errorMessage", "An unexpected system error occurred. Please try again.");
            request.setAttribute("email", email != null ? email.trim() : "");
            request.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(request, response);
        }
    }
}
