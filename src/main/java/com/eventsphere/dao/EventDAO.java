package com.eventsphere.dao;

import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;

import java.util.List;

/**
 * Data Access Object interface for event persistence.
 */
public interface EventDAO extends GenericDAO<Event, Long> {

    /**
     * Finds events matching a specific lifecycle status.
     *
     * @param status status to filter by
     * @return list of matching events
     */
    List<Event> findByStatus(EventStatus status);

    /**
     * Finds all events submitted by a specific organizer.
     *
     * @param organizerId organizer identifier
     * @return list of organizer's events
     */
    List<Event> findByOrganizerId(Long organizerId);

    /**
     * Finds upcoming approved events available for public viewing and registration.
     *
     * @return list of approved future events
     */
    List<Event> findUpcomingApprovedEvents();

    /**
     * Updates an event's workflow status (e.g. APPROVED, REJECTED, CANCELLED).
     *
     * @param eventId event identifier
     * @param status  new status
     * @return true if updated, false otherwise
     */
    boolean updateStatus(Long eventId, EventStatus status);

    /**
     * Returns total count of all events.
     *
     * @return total event count
     */
    int countTotalEvents();

    /**
     * Returns count of events with a specific status.
     *
     * @param status event status
     * @return matching event count
     */
    int countEventsByStatus(EventStatus status);

    /**
     * Retrieves the most recently created events.
     *
     * @param limit maximum records to return
     * @return list of recent events
     */
    List<Event> findRecentEvents(int limit);
}
