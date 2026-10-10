package com.eventsphere.service;

import com.eventsphere.exception.RegistrationException;
import com.eventsphere.model.AttendeeDashboardDTO;
import com.eventsphere.model.Registration;

/**
 * Service governing Attendee workflows, event discovery, real-time approval status synchronization,
 * and ticket reservation / purchase processing.
 */
public interface AttendeeService {

    /**
     * Aggregates dynamic attendee dashboard state including upcoming event catalog with live approval status,
     * confirmed registration history, and notification feed.
     *
     * @param attendeeId attendee user identifier
     * @return populated AttendeeDashboardDTO
     */
    AttendeeDashboardDTO getAttendeeDashboard(Long attendeeId);

    /**
     * Registers an attendee for an approved event with an available ticket tier.
     * Enforces:
     * 1. Event exists and persisted status is APPROVED (PENDING or REJECTED cannot be registered).
     * 2. Attendee is not already registered (prevents duplicate registrations).
     * 3. Ticket tier belongs to event and has available inventory (availableQuantity > 0).
     * 4. Atomically decrements ticket quota, creates Registration, creates TicketPurchase audit, and generates Notification.
     *
     * @param eventId    target event identifier
     * @param ticketId   selected ticket tier identifier
     * @param attendeeId authenticated attendee identifier
     * @return confirmed Registration record
     * @throws RegistrationException if validation fails or registration is ineligible
     */
    Registration registerForEvent(Long eventId, Long ticketId, Long attendeeId) throws RegistrationException;

    /**
     * Checks whether an attendee has already registered for an event.
     *
     * @param eventId    target event identifier
     * @param attendeeId authenticated attendee identifier
     * @return true if an existing confirmed registration exists
     */
    boolean isRegistered(Long eventId, Long attendeeId);
}
