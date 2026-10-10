package com.eventsphere.servlet;

import com.eventsphere.exception.EventException;
import com.eventsphere.model.Event;
import com.eventsphere.model.Registration;
import com.eventsphere.model.Ticket;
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
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.List;

/**
 * Controller managing Organizer Event lifecycle, details inspection, ticket tier configuration,
 * and review submission workflows.
 */
@WebServlet(name = "OrganizerEventServlet", urlPatterns = {"/organizer/events", "/organizer/events/*", "/organizer/event"})
public class OrganizerEventServlet extends HttpServlet {

    private final EventService eventService;

    public OrganizerEventServlet() {
        this.eventService = new EventServiceImpl();
    }

    public OrganizerEventServlet(EventService eventService) {
        this.eventService = eventService;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long organizerId = getAuthenticatedOrganizerId(request);
        if (organizerId == null) {
            response.sendRedirect(request.getContextPath() + "/login?authRequired=true");
            return;
        }

        String action = request.getParameter("action");
        String idParam = request.getParameter("id");

        // Support path-based parameters like /organizer/events/1 or /organizer/events/create
        String pathInfo = request.getPathInfo();
        if (pathInfo != null && !pathInfo.trim().isEmpty() && !"/".equals(pathInfo.trim())) {
            String sub = pathInfo.trim().substring(1);
            if ("create".equalsIgnoreCase(sub) || "new".equalsIgnoreCase(sub)) {
                action = "create";
            } else if (idParam == null || idParam.trim().isEmpty()) {
                idParam = sub;
            }
        }

        if ("create".equalsIgnoreCase(action) || "new".equalsIgnoreCase(action)) {
            request.setAttribute("isCreate", true);
            request.getRequestDispatcher("/WEB-INF/views/organizer/event-form.jsp").forward(request, response);
            return;
        }

        if (idParam != null && !idParam.trim().isEmpty()) {
            try {
                Long eventId = Long.parseLong(idParam.trim());
                Event event = eventService.getOrganizerEvent(eventId, organizerId);
                List<Ticket> tickets = eventService.getEventTickets(eventId, organizerId);
                List<Registration> registrations = eventService.getEventRegistrations(eventId, organizerId);
                int confirmedCount = eventService.getConfirmedAttendeeCount(eventId, organizerId);

                request.setAttribute("event", event);
                request.setAttribute("tickets", tickets);
                request.setAttribute("registrations", registrations);
                request.setAttribute("confirmedAttendees", confirmedCount);

                request.getRequestDispatcher("/WEB-INF/views/organizer/event-details.jsp").forward(request, response);
                return;
            } catch (EventException e) {
                request.getSession().setAttribute("errorMessage", e.getMessage());
                response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
                return;
            } catch (NumberFormatException e) {
                request.getSession().setAttribute("errorMessage", "Invalid event ID provided.");
                response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
                return;
            }
        }

        // Default redirect to organizer studio
        response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Long organizerId = getAuthenticatedOrganizerId(request);
        if (organizerId == null) {
            response.sendRedirect(request.getContextPath() + "/login?authRequired=true");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("create".equalsIgnoreCase(action)) {
                handleCreateEvent(request, response, organizerId);
            } else if ("edit".equalsIgnoreCase(action)) {
                handleEditEvent(request, response, organizerId);
            } else if ("submit".equalsIgnoreCase(action)) {
                handleSubmitForApproval(request, response, organizerId);
            } else if ("add_ticket".equalsIgnoreCase(action)) {
                handleAddTicketTier(request, response, organizerId);
            } else if ("edit_ticket".equalsIgnoreCase(action)) {
                handleEditTicketTier(request, response, organizerId);
            } else if ("delete_ticket".equalsIgnoreCase(action)) {
                handleDeleteTicketTier(request, response, organizerId);
            } else if ("approve".equalsIgnoreCase(action)) {
                // Explicitly block organizer from approving their own event
                request.getSession().setAttribute("errorMessage",
                        "Organizers are not authorized to approve events. Only administrators can approve events.");
                String idParam = request.getParameter("id");
                response.sendRedirect(request.getContextPath() + (idParam != null ? "/organizer/events?id=" + idParam : "/organizer/dashboard"));
            } else {
                response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            }
        } catch (EventException e) {
            request.getSession().setAttribute("errorMessage", e.getMessage());
            String idParam = request.getParameter("id");
            if (idParam == null) idParam = request.getParameter("eventId");
            if (idParam != null && !idParam.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + idParam);
            } else {
                response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            }
        }
    }

    private void handleCreateEvent(HttpServletRequest request, HttpServletResponse response, Long organizerId)
            throws IOException {
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String dateStr = request.getParameter("date");
        String timeStr = request.getParameter("time");
        String venue = request.getParameter("venue");

        LocalDate date;
        LocalTime time;
        try {
            date = LocalDate.parse(dateStr != null ? dateStr.trim() : "");
            time = LocalTime.parse(timeStr != null ? timeStr.trim() : "");
        } catch (DateTimeParseException e) {
            request.getSession().setAttribute("errorMessage", "Invalid event date or time format.");
            response.sendRedirect(request.getContextPath() + "/organizer/events?action=create");
            return;
        }

        Event created = eventService.createEvent(title, description, date, time, venue, organizerId);
        request.getSession().setAttribute("successMessage",
                "Event '" + created.getTitle() + "' was successfully created and submitted for Administrator review.");
        response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + created.getId());
    }

    private void handleEditEvent(HttpServletRequest request, HttpServletResponse response, Long organizerId)
            throws IOException {
        Long eventId = parseLongParam(request.getParameter("id"));
        if (eventId == null) {
            response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            return;
        }

        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String dateStr = request.getParameter("date");
        String timeStr = request.getParameter("time");
        String venue = request.getParameter("venue");

        LocalDate date;
        LocalTime time;
        try {
            date = LocalDate.parse(dateStr != null ? dateStr.trim() : "");
            time = LocalTime.parse(timeStr != null ? timeStr.trim() : "");
        } catch (DateTimeParseException e) {
            request.getSession().setAttribute("errorMessage", "Invalid event date or time format.");
            response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
            return;
        }

        eventService.updateEvent(eventId, organizerId, title, description, date, time, venue);
        request.getSession().setAttribute("successMessage", "Event details updated successfully.");
        response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
    }

    private void handleSubmitForApproval(HttpServletRequest request, HttpServletResponse response, Long organizerId)
            throws IOException {
        Long eventId = parseLongParam(request.getParameter("id"));
        if (eventId == null) {
            response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            return;
        }

        eventService.submitForApproval(eventId, organizerId);
        request.getSession().setAttribute("successMessage", "Event submitted for Administrator approval.");
        response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
    }

    private void handleAddTicketTier(HttpServletRequest request, HttpServletResponse response, Long organizerId)
            throws IOException {
        Long eventId = parseLongParam(request.getParameter("eventId"));
        if (eventId == null) {
            response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            return;
        }

        String ticketType = request.getParameter("ticketType");
        String priceStr = request.getParameter("price");
        String quantityStr = request.getParameter("quantity");

        BigDecimal price;
        int quantity;
        try {
            price = new BigDecimal(priceStr != null ? priceStr.trim() : "0.00");
            quantity = Integer.parseInt(quantityStr != null ? quantityStr.trim() : "0");
        } catch (Exception e) {
            request.getSession().setAttribute("errorMessage", "Invalid ticket pricing or quantity value.");
            response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
            return;
        }

        eventService.addTicketTier(eventId, organizerId, ticketType, price, quantity);
        request.getSession().setAttribute("successMessage", "Ticket tier '" + ticketType + "' added successfully.");
        response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
    }

    private void handleEditTicketTier(HttpServletRequest request, HttpServletResponse response, Long organizerId)
            throws IOException {
        Long eventId = parseLongParam(request.getParameter("eventId"));
        Long ticketId = parseLongParam(request.getParameter("ticketId"));
        if (eventId == null || ticketId == null) {
            response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            return;
        }

        String ticketType = request.getParameter("ticketType");
        String priceStr = request.getParameter("price");
        String quantityStr = request.getParameter("quantity");

        BigDecimal price;
        int quantity;
        try {
            price = new BigDecimal(priceStr != null ? priceStr.trim() : "0.00");
            quantity = Integer.parseInt(quantityStr != null ? quantityStr.trim() : "0");
        } catch (Exception e) {
            request.getSession().setAttribute("errorMessage", "Invalid ticket pricing or quantity value.");
            response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
            return;
        }

        eventService.updateTicketTier(ticketId, eventId, organizerId, ticketType, price, quantity);
        request.getSession().setAttribute("successMessage", "Ticket tier updated successfully.");
        response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
    }

    private void handleDeleteTicketTier(HttpServletRequest request, HttpServletResponse response, Long organizerId)
            throws IOException {
        Long eventId = parseLongParam(request.getParameter("eventId"));
        Long ticketId = parseLongParam(request.getParameter("ticketId"));
        if (eventId == null || ticketId == null) {
            response.sendRedirect(request.getContextPath() + "/organizer/dashboard");
            return;
        }

        eventService.deleteTicketTier(ticketId, eventId, organizerId);
        request.getSession().setAttribute("successMessage", "Ticket tier removed successfully.");
        response.sendRedirect(request.getContextPath() + "/organizer/events?id=" + eventId);
    }

    private Long getAuthenticatedOrganizerId(HttpServletRequest request) {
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

    private Long parseLongParam(String param) {
        if (param == null || param.trim().isEmpty()) {
            return null;
        }
        try {
            return Long.parseLong(param.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
