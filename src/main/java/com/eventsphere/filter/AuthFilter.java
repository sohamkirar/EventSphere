package com.eventsphere.filter;

import com.eventsphere.model.Role;
import com.eventsphere.model.User;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Jakarta Servlet Filter enforcing authentication and role-based access control (RBAC).
 * Guards /admin/*, /organizer/*, and /attendee/* URL patterns against unauthenticated
 * and unauthorized access.
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {"/*"})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Initialization if needed
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        String contextPath = httpRequest.getContextPath();
        String uri = httpRequest.getRequestURI();
        String path = uri.substring(contextPath.length());
        if (path.isEmpty()) {
            path = "/";
        }

        // 1. Allow public assets and public endpoints without authentication
        if (isPublicResource(path)) {
            chain.doFilter(request, response);
            return;
        }

        // 2. Check active authentication session
        HttpSession session = httpRequest.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        // 3. Handle unauthenticated access to protected routes
        if (currentUser == null) {
            if (isProtectedRoute(path)) {
                httpResponse.sendRedirect(contextPath + "/login?authRequired=true");
                return;
            }
            chain.doFilter(request, response);
            return;
        }

        // 4. Set anti-caching HTTP headers for all authenticated sessions
        httpResponse.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        httpResponse.setHeader("Pragma", "no-cache");
        httpResponse.setDateHeader("Expires", 0);

        // 5. Role-Based Access Control (RBAC) authorization checks
        Role userRole = currentUser.getRole();

        if (path.startsWith("/admin")) {
            if (userRole == Role.ADMIN) {
                chain.doFilter(request, response);
            } else {
                httpResponse.sendRedirect(contextPath + "/access-denied.jsp");
            }
            return;
        }

        if (path.startsWith("/organizer")) {
            if (userRole == Role.EVENT_ORGANIZER) {
                chain.doFilter(request, response);
            } else {
                httpResponse.sendRedirect(contextPath + "/access-denied.jsp");
            }
            return;
        }

        if (path.startsWith("/attendee")) {
            if (userRole == Role.ATTENDEE) {
                chain.doFilter(request, response);
            } else {
                httpResponse.sendRedirect(contextPath + "/access-denied.jsp");
            }
            return;
        }

        // Default: allow remaining requests
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // Cleanup if needed
    }

    private boolean isPublicResource(String path) {
        return path.startsWith("/assets/")
                || path.equals("/")
                || path.equals("/index.jsp")
                || path.equals("/login")
                || path.equals("/login.jsp")
                || path.equals("/register")
                || path.equals("/events")
                || path.startsWith("/events/")
                || path.equals("/event")
                || path.equals("/logout")
                || path.equals("/access-denied.jsp")
                || path.endsWith(".css")
                || path.endsWith(".js")
                || path.endsWith(".png")
                || path.endsWith(".jpg")
                || path.endsWith(".webp")
                || path.endsWith(".woff2")
                || path.endsWith(".svg")
                || path.endsWith(".ico");
    }

    private boolean isProtectedRoute(String path) {
        return path.startsWith("/admin")
                || path.startsWith("/organizer")
                || path.startsWith("/attendee");
    }
}
