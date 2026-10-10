package com.eventsphere.service;

import com.eventsphere.exception.EventException;
import com.eventsphere.model.Event;
import com.eventsphere.model.OrganizerSummaryDTO;
import com.eventsphere.model.Registration;
import com.eventsphere.model.Ticket;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

/**
 * Service interface governing event management, ticketing, and organizer operations.
 */
public interface EventService {

    /**
     * Retrieves all events created by a specific organizer.
     *
     * @param organizerId organizer identifier
     * @return list of organizer's events
     */
    List<Event> getOrganizerEvents(Long organizerId);

    /**
     * Retrieves an event owned by the given organizer, verifying ownership.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @return Event domain object
     * @throws EventException if event is not found or not owned by the organizer
     */
    Event getOrganizerEvent(Long eventId, Long organizerId) throws EventException;

    /**
     * Creates a new event for an organizer with initial status PENDING.
     *
     * @param title       event title
     * @param description event description
     * @param date        scheduled date
     * @param time        scheduled time
     * @param venue       event venue
     * @param organizerId organizer identifier
     * @return created Event with generated ID
     * @throws EventException if validation fails
     */
    Event createEvent(String title, String description, LocalDate date, LocalTime time, String venue, Long organizerId) throws EventException;

    /**
     * Updates an existing event owned by the organizer.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @param title       new title
     * @param description new description
     * @param date        new date
     * @param time        new time
     * @param venue       new venue
     * @return true if updated successfully
     * @throws EventException if validation fails or unauthorized
     */
    boolean updateEvent(Long eventId, Long organizerId, String title, String description, LocalDate date, LocalTime time, String venue) throws EventException;

    /**
     * Submits or resubmits a draft/rejected event for administrator review.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @return true if status was updated to PENDING
     * @throws EventException if unauthorized or event does not exist
     */
    boolean submitForApproval(Long eventId, Long organizerId) throws EventException;

    /**
     * Explicit guard demonstrating that organizers cannot approve their own events.
     * Always throws {@link EventException}.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @throws EventException always thrown to enforce authorization rules
     */
    void attemptOrganizerApproval(Long eventId, Long organizerId) throws EventException;

    /**
     * Retrieves all ticket tiers configured for an organizer's event.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @return list of tickets for the event
     * @throws EventException if unauthorized
     */
    List<Ticket> getEventTickets(Long eventId, Long organizerId) throws EventException;

    /**
     * Adds a new ticket tier to an organizer's event.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @param ticketType  tier name (e.g. VIP, General)
     * @param price       ticket price
     * @param quantity    total seat quota
     * @return created Ticket
     * @throws EventException if validation fails or unauthorized
     */
    Ticket addTicketTier(Long eventId, Long organizerId, String ticketType, BigDecimal price, int quantity) throws EventException;

    /**
     * Updates an existing ticket tier for an event.
     *
     * @param ticketId    ticket identifier
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @param ticketType  updated tier name
     * @param price       updated price
     * @param quantity    updated quota
     * @return true if updated successfully
     * @throws EventException if validation fails or unauthorized
     */
    boolean updateTicketTier(Long ticketId, Long eventId, Long organizerId, String ticketType, BigDecimal price, int quantity) throws EventException;

    /**
     * Deletes a ticket tier if no tickets have been sold.
     *
     * @param ticketId    ticket identifier
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @return true if deleted
     * @throws EventException if tickets have already been sold or unauthorized
     */
    boolean deleteTicketTier(Long ticketId, Long eventId, Long organizerId) throws EventException;

    /**
     * Retrieves all registered attendees for an event.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @return list of registrations
     * @throws EventException if unauthorized
     */
    List<Registration> getEventRegistrations(Long eventId, Long organizerId) throws EventException;

    /**
     * Computes the number of confirmed attendees for an event.
     *
     * @param eventId     event identifier
     * @param organizerId organizer identifier
     * @return count of confirmed registrations
     * @throws EventException if unauthorized
     */
    int getConfirmedAttendeeCount(Long eventId, Long organizerId) throws EventException;

    /**
     * Aggregates overview metrics and event summaries for an organizer's studio dashboard.
     *
     * @param organizerId organizer identifier
     * @return OrganizerSummaryDTO with computed metrics
     */
    OrganizerSummaryDTO getOrganizerSummary(Long organizerId);

    /**
     * Approves an event for public publication (Administrator action).
     *
     * @param eventId event identifier
     * @param adminId administrator identifier
     * @return true if updated
     * @throws EventException if event is not found
     */
    boolean approveEvent(Long eventId, Long adminId) throws EventException;

    /**
     * Rejects an event submission (Administrator action).
     *
     * @param eventId event identifier
     * @param adminId administrator identifier
     * @return true if updated
     * @throws EventException if event is not found
     */
    boolean rejectEvent(Long eventId, Long adminId) throws EventException;
}
