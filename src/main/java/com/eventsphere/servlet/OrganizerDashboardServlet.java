package com.eventsphere.servlet;

import com.eventsphere.model.OrganizerSummaryDTO;
import com.eventsphere.model.User;
import com.eventsphere.service.EventService;
import com.eventsphere.service.EventServiceImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Controller serving the dynamic Event Organizer dashboard studio with live metrics and event lists.
 */
@WebServlet(name = "OrganizerDashboardServlet", urlPatterns = {"/organizer/dashboard"})
public class OrganizerDashboardServlet extends HttpServlet {

    private final EventService eventService;

    public OrganizerDashboardServlet() {
        this.eventService = new EventServiceImpl();
    }

    public OrganizerDashboardServlet(EventService eventService) {
        this.eventService = eventService;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;
        Long organizerId = (currentUser != null) ? currentUser.getId() : null;
        if (organizerId == null && session != null && session.getAttribute("userId") != null) {
            Object rawId = session.getAttribute("userId");
            if (rawId instanceof Long) {
                organizerId = (Long) rawId;
            } else if (rawId instanceof Number) {
                organizerId = ((Number) rawId).longValue();
            } else {
                try {
                    organizerId = Long.parseLong(rawId.toString());
                } catch (NumberFormatException ignored) {}
            }
        }

        OrganizerSummaryDTO summary;
        if (organizerId != null) {
            summary = eventService.getOrganizerSummary(organizerId);
        } else {
            summary = new OrganizerSummaryDTO();
        }

        request.setAttribute("summary", summary);
        request.setAttribute("events", summary.getEvents());
        request.setAttribute("tickets", summary.getTickets());

        request.getRequestDispatcher("/WEB-INF/views/organizer/dashboard.jsp").forward(request, response);
    }
}
