package com.eventsphere.servlet;

import com.eventsphere.dao.EventDAO;
import com.eventsphere.dao.EventDAOImpl;
import com.eventsphere.exception.RegistrationException;
import com.eventsphere.model.AttendeeDashboardDTO;
import com.eventsphere.model.Event;
import com.eventsphere.model.Registration;
import com.eventsphere.model.User;
import com.eventsphere.service.AttendeeService;
import com.eventsphere.service.AttendeeServiceImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Controller serving the dynamic Attendee Portal dashboard with real-time approval status synchronization,
 * catalog browsing, ticket registration, and registration history.
 */
@WebServlet(name = "AttendeeDashboardServlet", urlPatterns = {"/attendee/dashboard"})
public class AttendeeDashboardServlet extends HttpServlet {

    private final AttendeeService attendeeService;
    private final EventDAO eventDAO;

    public AttendeeDashboardServlet() {
        this(new AttendeeServiceImpl(), new EventDAOImpl());
    }

    public AttendeeDashboardServlet(AttendeeService attendeeService) {
        this(attendeeService, new EventDAOImpl());
    }

    public AttendeeDashboardServlet(AttendeeService attendeeService, EventDAO eventDAO) {
        this.attendeeService = attendeeService;
        this.eventDAO = eventDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long attendeeId = getAuthenticatedAttendeeId(request);

        AttendeeDashboardDTO dashboard = attendeeService.getAttendeeDashboard(attendeeId);

        request.setAttribute("dashboard", dashboard);
        request.setAttribute("upcomingEvents", dashboard.getUpcomingEvents());
        request.setAttribute("registrations", dashboard.getRegistrations());
        request.setAttribute("notifications", dashboard.getNotifications());

        request.getRequestDispatcher("/WEB-INF/views/attendee/dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long attendeeId = getAuthenticatedAttendeeId(request);
        if (attendeeId == null) {
            response.sendRedirect(request.getContextPath() + "/login?authRequired=true");
            return;
        }

        String action = request.getParameter("action");
        if ("register".equalsIgnoreCase(action)) {
            String eventIdParam = request.getParameter("eventId");
            String ticketIdParam = request.getParameter("ticketId");

            if (eventIdParam == null || eventIdParam.trim().isEmpty()) {
                request.getSession().removeAttribute("successMessage");
                request.getSession().setAttribute("errorMessage", "Event ID is required to register.");
                response.sendRedirect(request.getContextPath() + "/attendee/dashboard");
                return;
            }

            try {
                Long eventId = Long.parseLong(eventIdParam.trim());
                Long ticketId = (ticketIdParam != null && !ticketIdParam.trim().isEmpty())
                        ? Long.parseLong(ticketIdParam.trim())
                        : null;

                Registration registration = attendeeService.registerForEvent(eventId, ticketId, attendeeId);

                // 1. Primary: Retrieve event title from the successfully saved registration record
                String eventTitle = (registration != null) ? registration.getEventTitle() : null;

                // 2. Secondary: Fallback to database lookup using the registered event's ID
                if (eventTitle == null || eventTitle.trim().isEmpty() || "null".equalsIgnoreCase(eventTitle.trim())) {
                    if (eventDAO != null) {
                        eventTitle = eventDAO.findById(eventId)
                                .map(Event::getTitle)
                                .orElse(null);
                    }
                }

                // 3. Tertiary: Fallback to submitted request parameter if present
                if (eventTitle == null || eventTitle.trim().isEmpty() || "null".equalsIgnoreCase(eventTitle.trim())) {
                    String titleParam = request.getParameter("eventTitle");
                    if (titleParam != null && !titleParam.trim().isEmpty()) {
                        eventTitle = titleParam.trim();
                    } else {
                        eventTitle = "Event #" + eventId;
                    }
                }

                request.getSession().removeAttribute("errorMessage");
                request.getSession().setAttribute("successMessage",
                        "Successfully registered for '" + eventTitle + "'! Your ticket pass is confirmed.");
            } catch (RegistrationException e) {
                request.getSession().removeAttribute("successMessage");
                request.getSession().setAttribute("errorMessage", e.getMessage());
            } catch (NumberFormatException e) {
                request.getSession().removeAttribute("successMessage");
                request.getSession().setAttribute("errorMessage", "Invalid event or ticket identifier format.");
            } catch (Exception e) {
                request.getSession().removeAttribute("successMessage");
                request.getSession().setAttribute("errorMessage", "An unexpected error occurred during registration. Please try again.");
            }
        }

        response.sendRedirect(request.getContextPath() + "/attendee/dashboard");
    }

    private Long getAuthenticatedAttendeeId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            User user = (User) session.getAttribute("user");
            if (user != null) {
                return user.getId();
            }
            Object rawId = session.getAttribute("userId");
            if (rawId instanceof Long) {
                return (Long) rawId;
            } else if (rawId instanceof Number) {
                return ((Number) rawId).longValue();
            } else if (rawId != null) {
                try {
                    return Long.parseLong(rawId.toString());
                } catch (NumberFormatException ignored) {}
            }
        }
        return null;
    }
}
