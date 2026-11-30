package com.eventsphere.servlet;

import com.eventsphere.dao.RegistrationDAO;
import com.eventsphere.dao.RegistrationDAOImpl;
import com.eventsphere.model.EventStatus;
import com.eventsphere.model.PublicEventDTO;
import com.eventsphere.model.Registration;
import com.eventsphere.model.Role;
import com.eventsphere.model.User;
import com.eventsphere.util.PublicCatalogHelper;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Optional;

/**
 * Public catalog controller serving the Event Listing (/events) and Event Details (/event?id=...) pages.
 */
@WebServlet(name = "EventsServlet", urlPatterns = {"/events", "/event"})
public class EventsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.trim().isEmpty()) {
            handleEventDetails(request, response, idParam.trim());
            return;
        }

        String query = request.getParameter("q");
        String category = request.getParameter("category");
        String normalizedQuery = (query != null) ? query.trim().toLowerCase(Locale.ENGLISH) : "";
        String normalizedCategory = (category != null && !category.trim().isEmpty())
                ? category.trim().toUpperCase(Locale.ENGLISH)
                : "ALL";

        List<PublicEventDTO> allEvents = PublicCatalogHelper.loadApprovedCatalog();
        List<PublicEventDTO> filtered = new ArrayList<>();

        for (PublicEventDTO dto : allEvents) {
            if (!"ALL".equals(normalizedCategory) && !normalizedCategory.equals(dto.getCategory())) {
                continue;
            }
            if (!normalizedQuery.isEmpty()) {
                String title = dto.getEvent().getTitle() != null ? dto.getEvent().getTitle().toLowerCase(Locale.ENGLISH) : "";
                String desc = dto.getEvent().getDescription() != null ? dto.getEvent().getDescription().toLowerCase(Locale.ENGLISH) : "";
                String venue = dto.getEvent().getVenue() != null ? dto.getEvent().getVenue().toLowerCase(Locale.ENGLISH) : "";
                if (!title.contains(normalizedQuery) && !desc.contains(normalizedQuery) && !venue.contains(normalizedQuery)) {
                    continue;
                }
            }
            filtered.add(dto);
        }

        request.setAttribute("events", filtered);
        request.setAttribute("totalCatalogCount", allEvents.size());
        request.setAttribute("searchQuery", query != null ? query.trim() : "");
        request.setAttribute("selectedCategory", normalizedCategory);

        request.getRequestDispatcher("/WEB-INF/views/events.jsp").forward(request, response);
    }

    private void handleEventDetails(HttpServletRequest request, HttpServletResponse response, String idParam)
            throws ServletException, IOException {
        Long eventId;
        try {
            eventId = Long.parseLong(idParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/events");
            return;
        }

        Optional<PublicEventDTO> dtoOpt = PublicCatalogHelper.loadEventById(eventId);
        if (dtoOpt.isEmpty()) {
            request.setAttribute("notFoundMessage", "The requested event could not be found.");
            request.getRequestDispatcher("/WEB-INF/views/events.jsp").forward(request, response);
            return;
        }

        PublicEventDTO dto = dtoOpt.get();
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        boolean canViewUnapproved = currentUser != null && (
                currentUser.getRole() == Role.ADMIN ||
                (currentUser.getRole() == Role.EVENT_ORGANIZER && currentUser.getId().equals(dto.getEvent().getOrganizerId()))
        );

        if (dto.getEvent().getStatus() != EventStatus.APPROVED && !canViewUnapproved) {
            request.setAttribute("notFoundMessage", "This event is currently not open for public listing.");
            request.getRequestDispatcher("/WEB-INF/views/events.jsp").forward(request, response);
            return;
        }

        boolean alreadyRegistered = false;
        Registration existingRegistration = null;
        if (currentUser != null && currentUser.getRole() == Role.ATTENDEE) {
            try {
                RegistrationDAO regDAO = new RegistrationDAOImpl();
                Optional<Registration> regOpt = regDAO.findByEventAndAttendee(eventId, currentUser.getId());
                if (regOpt.isPresent() && regOpt.get().isConfirmed()) {
                    alreadyRegistered = true;
                    existingRegistration = regOpt.get();
                }
            } catch (Exception ignored) {
            }
        }

        request.setAttribute("eventDto", dto);
        request.setAttribute("alreadyRegistered", alreadyRegistered);
        request.setAttribute("existingRegistration", existingRegistration);
        request.getRequestDispatcher("/WEB-INF/views/event-details.jsp").forward(request, response);
    }
}
