package com.eventsphere.service;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.dao.EventDAO;
import com.eventsphere.dao.EventDAOImpl;
import com.eventsphere.dao.RegistrationDAO;
import com.eventsphere.dao.RegistrationDAOImpl;
import com.eventsphere.dao.TicketDAO;
import com.eventsphere.dao.TicketDAOImpl;
import com.eventsphere.exception.EventException;
import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;
import com.eventsphere.model.OrganizerSummaryDTO;
import com.eventsphere.model.Registration;
import com.eventsphere.model.Ticket;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

/**
 * Default implementation of {@link EventService} utilizing standard JDBC DAOs.
 */
public class EventServiceImpl implements EventService {

    private final EventDAO eventDAO;
    private final TicketDAO ticketDAO;
    private final RegistrationDAO registrationDAO;
    private final ActivityLogDAO activityLogDAO;

    public EventServiceImpl() {
        this.eventDAO = new EventDAOImpl();
        this.ticketDAO = new TicketDAOImpl();
        this.registrationDAO = new RegistrationDAOImpl();
        this.activityLogDAO = new ActivityLogDAOImpl();
    }

    public EventServiceImpl(EventDAO eventDAO, TicketDAO ticketDAO,
                            RegistrationDAO registrationDAO, ActivityLogDAO activityLogDAO) {
        this.eventDAO = eventDAO;
        this.ticketDAO = ticketDAO;
        this.registrationDAO = registrationDAO;
        this.activityLogDAO = activityLogDAO;
    }

    @Override
    public List<Event> getOrganizerEvents(Long organizerId) {
        if (organizerId == null) {
            return Collections.emptyList();
        }
        return eventDAO.findByOrganizerId(organizerId);
    }

    @Override
    public Event getOrganizerEvent(Long eventId, Long organizerId) throws EventException {
        if (eventId == null || organizerId == null) {
            throw new EventException("Event ID and Organizer ID must not be null.");
        }
        Optional<Event> eventOpt = eventDAO.findById(eventId);
        if (eventOpt.isEmpty()) {
            throw new EventException("Event not found with ID: " + eventId);
        }
        Event event = eventOpt.get();
        if (!organizerId.equals(event.getOrganizerId())) {
            throw new EventException("Access denied: You do not have permission to manage this event.");
        }
        return event;
    }

    @Override
    public Event createEvent(String title, String description, LocalDate date, LocalTime time,
                             String venue, Long organizerId) throws EventException {
        if (organizerId == null) {
            throw new EventException("Organizer identifier is required.");
        }
        if (title == null || title.trim().isEmpty()) {
            throw new EventException("Event title is required.");
        }
        if (date == null) {
            throw new EventException("Event date is required.");
        }
        if (time == null) {
            throw new EventException("Event time is required.");
        }
        if (venue == null || venue.trim().isEmpty()) {
            throw new EventException("Event venue / location is required.");
        }

        Event newEvent = new Event();
        newEvent.setTitle(title.trim());
        newEvent.setDescription(description != null ? description.trim() : "");
        newEvent.setDate(date);
        newEvent.setTime(time);
        newEvent.setVenue(venue.trim());
        newEvent.setOrganizerId(organizerId);
        newEvent.setStatus(EventStatus.PENDING); // Initial status pending administrator review

        Event saved = eventDAO.save(newEvent);
        activityLogDAO.log(organizerId, "EVENT_CREATED",
                "Organizer created event '" + saved.getTitle() + "' (ID: " + saved.getId() + ") awaiting admin review.");
        return saved;
    }

    @Override
    public boolean updateEvent(Long eventId, Long organizerId, String title, String description,
                               LocalDate date, LocalTime time, String venue) throws EventException {
        Event event = getOrganizerEvent(eventId, organizerId);

        if (title == null || title.trim().isEmpty()) {
            throw new EventException("Event title cannot be blank.");
        }
        if (date == null) {
            throw new EventException("Event date is required.");
        }
        if (time == null) {
            throw new EventException("Event time is required.");
        }
        if (venue == null || venue.trim().isEmpty()) {
            throw new EventException("Event venue cannot be blank.");
        }

        event.setTitle(title.trim());
        event.setDescription(description != null ? description.trim() : "");
        event.setDate(date);
        event.setTime(time);
        event.setVenue(venue.trim());

        // Note: Organizers cannot alter status to APPROVED. Status remains as is or PENDING.
        boolean updated = eventDAO.update(event);
        if (updated) {
            activityLogDAO.log(organizerId, "EVENT_UPDATED",
                    "Organizer updated event details for '" + event.getTitle() + "' (ID: " + eventId + ").");
        }
        return updated;
    }

    @Override
    public boolean submitForApproval(Long eventId, Long organizerId) throws EventException {
        Event event = getOrganizerEvent(eventId, organizerId);
        boolean updated = eventDAO.updateStatus(eventId, EventStatus.PENDING);
        if (updated) {
            activityLogDAO.log(organizerId, "EVENT_SUBMITTED",
                    "Organizer submitted event '" + event.getTitle() + "' (ID: " + eventId + ") for admin approval.");
        }
        return updated;
    }

    @Override
    public void attemptOrganizerApproval(Long eventId, Long organizerId) throws EventException {
        // Enforce university rubric and security model: Organizers cannot approve their own events.
        throw new EventException("Organizers are not authorized to approve events. Only administrators can approve events.");
    }

    @Override
    public List<Ticket> getEventTickets(Long eventId, Long organizerId) throws EventException {
        getOrganizerEvent(eventId, organizerId); // Verify ownership
        return ticketDAO.findByEventId(eventId);
    }

    @Override
    public Ticket addTicketTier(Long eventId, Long organizerId, String ticketType, BigDecimal price, int quantity) throws EventException {
        Event event = getOrganizerEvent(eventId, organizerId); // Verify ownership

        if (ticketType == null || ticketType.trim().isEmpty()) {
            throw new EventException("Ticket tier name is required.");
        }
        if (price == null || price.compareTo(BigDecimal.ZERO) < 0) {
            throw new EventException("Ticket price must be zero or positive.");
        }
        if (quantity <= 0) {
            throw new EventException("Ticket quota must be greater than zero.");
        }

        Ticket ticket = new Ticket();
        ticket.setEventId(eventId);
        ticket.setTicketType(ticketType.trim());
        ticket.setPrice(price);
        ticket.setQuantity(quantity);
        ticket.setAvailableQuantity(quantity);

        Ticket saved = ticketDAO.save(ticket);
        activityLogDAO.log(organizerId, "TICKET_TIER_CREATED",
                "Organizer added ticket tier '" + ticket.getTicketType() + "' to event '" + event.getTitle() + "'.");
        return saved;
    }

    @Override
    public boolean updateTicketTier(Long ticketId, Long eventId, Long organizerId, String ticketType, BigDecimal price, int quantity) throws EventException {
        Event event = getOrganizerEvent(eventId, organizerId); // Verify ownership

        if (ticketId == null) {
            throw new EventException("Ticket ID is required.");
        }
        Ticket ticket = ticketDAO.findById(ticketId)
                .orElseThrow(() -> new EventException("Ticket tier not found with ID: " + ticketId));

        if (!eventId.equals(ticket.getEventId())) {
            throw new EventException("Ticket does not belong to the specified event.");
        }
        if (ticketType == null || ticketType.trim().isEmpty()) {
            throw new EventException("Ticket tier name is required.");
        }
        if (price == null || price.compareTo(BigDecimal.ZERO) < 0) {
            throw new EventException("Ticket price must be zero or positive.");
        }
        if (quantity <= 0) {
            throw new EventException("Ticket quota must be greater than zero.");
        }

        int soldCount = ticket.getQuantity() - ticket.getAvailableQuantity();
        if (quantity < soldCount) {
            throw new EventException("Ticket quota (" + quantity + ") cannot be less than already claimed tickets (" + soldCount + ").");
        }

        ticket.setTicketType(ticketType.trim());
        ticket.setPrice(price);
        ticket.setQuantity(quantity);
        ticket.setAvailableQuantity(quantity - soldCount);

        boolean updated = ticketDAO.update(ticket);
        if (updated) {
            activityLogDAO.log(organizerId, "TICKET_TIER_UPDATED",
                    "Organizer updated ticket tier '" + ticketType + "' on event '" + event.getTitle() + "'.");
        }
        return updated;
    }

    @Override
    public boolean deleteTicketTier(Long ticketId, Long eventId, Long organizerId) throws EventException {
        Event event = getOrganizerEvent(eventId, organizerId); // Verify ownership

        if (ticketId == null) {
            throw new EventException("Ticket ID is required.");
        }
        Ticket ticket = ticketDAO.findById(ticketId)
                .orElseThrow(() -> new EventException("Ticket tier not found with ID: " + ticketId));

        if (!eventId.equals(ticket.getEventId())) {
            throw new EventException("Ticket does not belong to the specified event.");
        }

        int soldCount = ticket.getQuantity() - ticket.getAvailableQuantity();
        if (soldCount > 0) {
            throw new EventException("Cannot delete ticket tier: " + soldCount + " ticket(s) have already been booked.");
        }

        boolean deleted = ticketDAO.deleteById(ticketId);
        if (deleted) {
            activityLogDAO.log(organizerId, "TICKET_TIER_DELETED",
                    "Organizer deleted ticket tier '" + ticket.getTicketType() + "' from event '" + event.getTitle() + "'.");
        }
        return deleted;
    }

    @Override
    public List<Registration> getEventRegistrations(Long eventId, Long organizerId) throws EventException {
        getOrganizerEvent(eventId, organizerId); // Verify ownership
        return registrationDAO.findByEventId(eventId);
    }

    @Override
    public int getConfirmedAttendeeCount(Long eventId, Long organizerId) throws EventException {
        List<Registration> registrations = getEventRegistrations(eventId, organizerId);
        int count = 0;
        for (Registration r : registrations) {
            if (r.isConfirmed()) {
                count++;
            }
        }
        return count;
    }

    @Override
    public OrganizerSummaryDTO getOrganizerSummary(Long organizerId) {
        if (organizerId == null) {
            return new OrganizerSummaryDTO();
        }

        List<Event> events = eventDAO.findByOrganizerId(organizerId);
        int totalEvents = events.size();
        int confirmedAttendees = 0;
        int ticketsSold = 0;
        BigDecimal grossSales = BigDecimal.ZERO;
        List<Ticket> allTickets = new ArrayList<>();

        for (Event event : events) {
            List<Ticket> tickets = ticketDAO.findByEventId(event.getId());
            allTickets.addAll(tickets);
            for (Ticket t : tickets) {
                int sold = t.getQuantity() - t.getAvailableQuantity();
                if (sold > 0) {
                    ticketsSold += sold;
                    if (t.getPrice() != null) {
                        grossSales = grossSales.add(t.getPrice().multiply(BigDecimal.valueOf(sold)));
                    }
                }
            }

            List<Registration> regs = registrationDAO.findByEventId(event.getId());
            for (Registration r : regs) {
                if (r.isConfirmed()) {
                    confirmedAttendees++;
                }
            }
        }

        return new OrganizerSummaryDTO(totalEvents, confirmedAttendees, ticketsSold, grossSales, events, allTickets);
    }

    @Override
    public boolean approveEvent(Long eventId, Long adminId) throws EventException {
        if (eventId == null) {
            throw new EventException("Event ID is required for approval.");
        }
        Optional<Event> eventOpt = eventDAO.findById(eventId);
        if (eventOpt.isEmpty()) {
            throw new EventException("Event not found with ID: " + eventId);
        }
        Event event = eventOpt.get();
        boolean updated = eventDAO.updateStatus(eventId, EventStatus.APPROVED);
        if (updated) {
            activityLogDAO.log(adminId, "EVENT_APPROVED",
                    "Administrator approved event: " + event.getTitle() + " (ID: " + eventId + ")");
        }
        return updated;
    }

    @Override
    public boolean rejectEvent(Long eventId, Long adminId) throws EventException {
        if (eventId == null) {
            throw new EventException("Event ID is required for rejection.");
        }
        Optional<Event> eventOpt = eventDAO.findById(eventId);
        if (eventOpt.isEmpty()) {
            throw new EventException("Event not found with ID: " + eventId);
        }
        Event event = eventOpt.get();
        boolean updated = eventDAO.updateStatus(eventId, EventStatus.REJECTED);
        if (updated) {
            activityLogDAO.log(adminId, "EVENT_REJECTED",
                    "Administrator rejected event: " + event.getTitle() + " (ID: " + eventId + ")");
        }
        return updated;
    }
}
