package com.eventsphere.service;

import com.eventsphere.dao.*;
import com.eventsphere.exception.DatabaseException;
import com.eventsphere.exception.RegistrationException;
import com.eventsphere.model.*;
import com.eventsphere.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Standard implementation of {@link AttendeeService} with JDBC persistence,
 * real-time approval status synchronization, and quota controls.
 */
public class AttendeeServiceImpl implements AttendeeService {

    private final EventDAO eventDAO;
    private final TicketDAO ticketDAO;
    private final RegistrationDAO registrationDAO;
    private final NotificationDAO notificationDAO;
    private final ActivityLogDAO activityLogDAO;

    public AttendeeServiceImpl() {
        this.eventDAO = new EventDAOImpl();
        this.ticketDAO = new TicketDAOImpl();
        this.registrationDAO = new RegistrationDAOImpl();
        this.notificationDAO = new NotificationDAOImpl();
        this.activityLogDAO = new ActivityLogDAOImpl();
    }

    public AttendeeServiceImpl(EventDAO eventDAO, TicketDAO ticketDAO,
                               RegistrationDAO registrationDAO, NotificationDAO notificationDAO,
                               ActivityLogDAO activityLogDAO) {
        this.eventDAO = eventDAO;
        this.ticketDAO = ticketDAO;
        this.registrationDAO = registrationDAO;
        this.notificationDAO = notificationDAO;
        this.activityLogDAO = activityLogDAO;
    }

    @Override
    public AttendeeDashboardDTO getAttendeeDashboard(Long attendeeId) {
        // 1. Retrieve all events from database to display active catalog
        List<Event> allEvents = eventDAO.findAll();
        List<AttendeeEventDTO> catalog = new ArrayList<>();

        for (Event event : allEvents) {
            // Only show APPROVED or PENDING events in public attendee preview (exclude REJECTED or CANCELLED)
            if (event.getStatus() == EventStatus.REJECTED || event.getStatus() == EventStatus.CANCELLED) {
                continue;
            }

            List<Ticket> tickets = ticketDAO.findByEventId(event.getId());
            int totalAvailable = 0;
            for (Ticket t : tickets) {
                if (t.getAvailableQuantity() != null) {
                    totalAvailable += t.getAvailableQuantity();
                }
            }

            Optional<Registration> existingReg = (attendeeId != null)
                    ? registrationDAO.findByEventAndAttendee(event.getId(), attendeeId)
                    : Optional.empty();

            boolean isRegistered = existingReg.isPresent() && existingReg.get().isConfirmed();
            boolean underReview = (event.getStatus() == EventStatus.PENDING);
            boolean isOpen = (event.getStatus() == EventStatus.APPROVED && !isRegistered && totalAvailable > 0);
            boolean isSoldOut = (event.getStatus() == EventStatus.APPROVED && !isRegistered && totalAvailable <= 0);

            AttendeeEventDTO dto = new AttendeeEventDTO(
                    event,
                    isRegistered,
                    isOpen,
                    isSoldOut,
                    underReview,
                    totalAvailable,
                    tickets
            );

            if (existingReg.isPresent()) {
                Registration reg = existingReg.get();
                dto.setUserRegistrationId(reg.getId());
                dto.setUserTicketType(reg.getTicketType());
            }

            catalog.add(dto);
        }

        // 2. Retrieve attendee's confirmed registration history
        List<Registration> registrations = (attendeeId != null)
                ? registrationDAO.findByAttendeeId(attendeeId)
                : Collections.emptyList();

        // 3. Retrieve in-app notifications
        List<Notification> notifications = (attendeeId != null)
                ? notificationDAO.findByUserId(attendeeId)
                : Collections.emptyList();

        int confirmedCount = 0;
        for (Registration r : registrations) {
            if (r.isConfirmed()) {
                confirmedCount++;
            }
        }

        int unreadCount = (attendeeId != null)
                ? notificationDAO.countUnreadByUserId(attendeeId)
                : 0;

        return new AttendeeDashboardDTO(catalog, registrations, notifications, confirmedCount, unreadCount);
    }

    @Override
    public Registration registerForEvent(Long eventId, Long ticketId, Long attendeeId) throws RegistrationException {
        if (eventId == null || attendeeId == null) {
            throw new RegistrationException("Event ID and Attendee ID are required.");
        }

        // 1. Validate event exists and persisted status is APPROVED
        Event event = eventDAO.findById(eventId)
                .orElseThrow(() -> new RegistrationException("Event not found with ID: " + eventId));

        if (event.getStatus() != EventStatus.APPROVED) {
            throw new RegistrationException("Cannot register: Event '" + event.getTitle() +
                    "' is not currently approved (status: " + event.getStatus().getDisplayLabel() + ") and not open for registrations.");
        }

        // 2. Prevent duplicate registrations
        Optional<Registration> existingReg = registrationDAO.findByEventAndAttendee(eventId, attendeeId);
        if (existingReg.isPresent() && existingReg.get().isConfirmed()) {
            throw new RegistrationException("You are already registered for event '" + event.getTitle() + "'.");
        }

        // If ticketId is not explicitly specified, auto-select the first available tier
        final Long effectiveTicketId;
        if (ticketId == null) {
            List<Ticket> availableTiers = ticketDAO.findByEventId(eventId);
            effectiveTicketId = availableTiers.stream()
                    .filter(t -> t.getAvailableQuantity() != null && t.getAvailableQuantity() > 0)
                    .map(Ticket::getId)
                    .findFirst()
                    .orElseThrow(() -> new RegistrationException("No ticket tiers with available quota exist for this event."));
        } else {
            effectiveTicketId = ticketId;
        }

        // 3. Validate ticket tier and availability
        Ticket ticket = ticketDAO.findById(effectiveTicketId)
                .orElseThrow(() -> new RegistrationException("Ticket tier not found with ID: " + effectiveTicketId));

        if (!eventId.equals(ticket.getEventId())) {
            throw new RegistrationException("Selected ticket does not belong to the specified event.");
        }

        if (ticket.getAvailableQuantity() == null || ticket.getAvailableQuantity() <= 0) {
            throw new RegistrationException("Selected ticket tier '" + ticket.getTicketType() + "' is sold out.");
        }

        // 4. Construct registration model
        Registration reg = new Registration();
        reg.setEventId(eventId);
        reg.setAttendeeId(attendeeId);
        reg.setTicketId(effectiveTicketId);
        reg.setStatus(RegistrationStatus.CONFIRMED);
        reg.setRegistrationDate(LocalDateTime.now());
        reg.setAmount(ticket.getPrice() != null ? ticket.getPrice() : BigDecimal.ZERO);
        reg.setEventTitle(event.getTitle());
        reg.setTicketType(ticket.getTicketType());

        // Generate unique transaction identifier
        String txnId = generateTransactionId(null);

        // 5. Atomic execution: quota check/decrement, registration persistence, purchase record
        // All executed in a single ACID database transaction with rollback on failure or constraint violation
        Registration savedReg;
        try {
            savedReg = registrationDAO.registerAtomic(reg, reg.getAmount(), txnId);
        } catch (RegistrationException e) {
            if (e.getMessage() != null && e.getMessage().toLowerCase().contains("already registered")) {
                throw new RegistrationException("You are already registered for event '" + event.getTitle() + "'.");
            }
            throw e;
        }

        // Ensure returned registration record carries all display details
        if (savedReg.getEventTitle() == null) {
            savedReg.setEventTitle(event.getTitle());
        }
        if (savedReg.getTicketType() == null) {
            savedReg.setTicketType(ticket.getTicketType());
        }
        if (savedReg.getAmount() == null) {
            savedReg.setAmount(reg.getAmount());
        }
        if (savedReg.getTransactionId() == null) {
            savedReg.setTransactionId(txnId);
        }

        // 6. Post-commit notification (non-blocking)
        String notifMsg = "Your registration for '" + event.getTitle() + "' (" + ticket.getTicketType() + ") has been confirmed!";
        Notification notif = new Notification(null, attendeeId, eventId, notifMsg, false);
        try {
            notificationDAO.save(notif);
        } catch (Exception ignored) {}

        // 7. Post-commit audit logging (non-blocking)
        try {
            activityLogDAO.log(attendeeId, "EVENT_REGISTERED",
                    "Attendee registered for event '" + event.getTitle() + "' (Ticket: " + ticket.getTicketType() + ", TXN: " + savedReg.getTransactionId() + ")");
        } catch (Exception ignored) {}

        return savedReg;
    }

    @Override
    public boolean isRegistered(Long eventId, Long attendeeId) {
        if (eventId == null || attendeeId == null) return false;
        Optional<Registration> reg = registrationDAO.findByEventAndAttendee(eventId, attendeeId);
        return reg.isPresent() && reg.get().isConfirmed();
    }

    private String generateTransactionId(Long regId) {
        int year = LocalDate.now().getYear();
        String uniqueSuffix = UUID.randomUUID().toString().substring(0, 4).toUpperCase();
        long idVal = (regId != null) ? regId : System.currentTimeMillis() % 10000;
        return String.format("TXN-%d-%04d-%s", year, idVal, uniqueSuffix);
    }
}
