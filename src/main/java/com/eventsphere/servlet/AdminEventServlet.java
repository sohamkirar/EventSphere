package com.eventsphere.servlet;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.dao.EventDAO;
import com.eventsphere.dao.EventDAOImpl;
import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;
import com.eventsphere.model.User;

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
 * Controller managing Admin Event Approvals and submission workflows.
 */
@WebServlet(name = "AdminEventServlet", urlPatterns = {"/admin/events"})
public class AdminEventServlet extends HttpServlet {

    private final EventDAO eventDAO;
    private final ActivityLogDAO activityLogDAO;

    public AdminEventServlet() {
        this.eventDAO = new EventDAOImpl();
        this.activityLogDAO = new ActivityLogDAOImpl();
    }

    public AdminEventServlet(EventDAO eventDAO, ActivityLogDAO activityLogDAO) {
        this.eventDAO = eventDAO;
        this.activityLogDAO = activityLogDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String filter = request.getParameter("filter");
        List<Event> events;

        if (filter != null && !filter.trim().isEmpty() && !"ALL".equalsIgnoreCase(filter)) {
            try {
                EventStatus status = EventStatus.fromString(filter);
                events = eventDAO.findByStatus(status);
                request.setAttribute("selectedFilter", status.name());
            } catch (IllegalArgumentException e) {
                events = eventDAO.findAll();
                request.setAttribute("selectedFilter", "ALL");
            }
        } else {
            events = eventDAO.findAll();
            request.setAttribute("selectedFilter", "ALL");
        }

        request.setAttribute("events", events);
        request.setAttribute("statuses", EventStatus.values());
        request.getRequestDispatcher("/WEB-INF/views/admin/events.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        String eventIdParam = request.getParameter("eventId");

        if (eventIdParam == null || eventIdParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/events");
            return;
        }

        Long eventId;
        try {
            eventId = Long.parseLong(eventIdParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/events");
            return;
        }

        HttpSession session = request.getSession(false);
        User currentAdmin = (session != null) ? (User) session.getAttribute("user") : null;
        Long adminId = (currentAdmin != null) ? currentAdmin.getId() : null;

        Optional<Event> eventOpt = eventDAO.findById(eventId);
        if (eventOpt.isEmpty()) {
            request.getSession().setAttribute("errorMessage", "Event not found.");
            response.sendRedirect(request.getContextPath() + "/admin/events");
            return;
        }

        Event event = eventOpt.get();

        if ("approve".equalsIgnoreCase(action)) {
            eventDAO.updateStatus(eventId, EventStatus.APPROVED);
            activityLogDAO.log(adminId, "EVENT_APPROVED", "Admin approved event: " + event.getTitle() + " (ID: " + eventId + ")");
            request.getSession().setAttribute("successMessage", "Event '" + event.getTitle() + "' has been APPROVED.");
        } else if ("reject".equalsIgnoreCase(action)) {
            eventDAO.updateStatus(eventId, EventStatus.REJECTED);
            activityLogDAO.log(adminId, "EVENT_REJECTED", "Admin rejected event: " + event.getTitle() + " (ID: " + eventId + ")");
            request.getSession().setAttribute("successMessage", "Event '" + event.getTitle() + "' has been REJECTED.");
        }

        response.sendRedirect(request.getContextPath() + "/admin/events");
    }
}
