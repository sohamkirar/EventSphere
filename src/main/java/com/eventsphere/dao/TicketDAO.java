package com.eventsphere.dao;

import com.eventsphere.model.Ticket;

import java.util.List;

/**
 * Data Access Object interface for ticket tier and inventory operations.
 */
public interface TicketDAO extends GenericDAO<Ticket, Long> {

    /**
     * Retrieves all ticket tiers configured for a specific event.
     *
     * @param eventId event identifier
     * @return list of tickets for this event
     */
    List<Ticket> findByEventId(Long eventId);

    /**
     * Atomically decreases available ticket quantity upon registration.
     *
     * @param ticketId ticket identifier
     * @param count    number of tickets booked
     * @return true if inventory was successfully decremented, false if insufficient inventory
     */
    boolean decreaseAvailableQuantity(Long ticketId, int count);

    /**
     * Atomically restores available ticket quantity upon cancellation or refund.
     *
     * @param ticketId ticket identifier
     * @param count    number of tickets restored
     * @return true if updated, false otherwise
     */
    boolean increaseAvailableQuantity(Long ticketId, int count);
}
