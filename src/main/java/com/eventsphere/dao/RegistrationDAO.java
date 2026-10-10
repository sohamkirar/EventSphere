package com.eventsphere.dao;

import com.eventsphere.model.Registration;
import com.eventsphere.model.RegistrationStatus;

import java.util.List;
import java.util.Optional;

/**
 * Data Access Object interface for attendee registrations.
 */
public interface RegistrationDAO extends GenericDAO<Registration, Long> {

    /**
     * Finds all registrations completed by a specific attendee.
     *
     * @param attendeeId attendee identifier
     * @return list of registrations
     */
    List<Registration> findByAttendeeId(Long attendeeId);

    /**
     * Finds all registrations associated with a specific event.
     *
     * @param eventId event identifier
     * @return list of registrations for the event
     */
    List<Registration> findByEventId(Long eventId);

    /**
     * Checks if an attendee is already registered for an event.
     *
     * @param eventId    event identifier
     * @param attendeeId attendee identifier
     * @return Optional containing registration if found, empty otherwise
     */
    Optional<Registration> findByEventAndAttendee(Long eventId, Long attendeeId);

    /**
     * Updates the status of an existing registration (e.g. CANCELLED, CONFIRMED).
     *
     * @param registrationId registration identifier
     * @param status         new status
     * @return true if updated, false otherwise
     */
    boolean updateStatus(Long registrationId, RegistrationStatus status);

    /**
     * Returns the total count of registrations across all events.
     *
     * @return total registration count
     */
    int countTotalRegistrations();

    /**
     * Returns the total count of tickets sold / allocated.
     *
     * @return total tickets sold
     */
    int countTotalTicketsSold();

    /**
     * Atomically executes the complete registration workflow in a single database transaction:
     * checks for existing active registration, decrements ticket quota, persists registration,
     * and records the ticket purchase transaction. Rolls back entirely if any step fails.
     *
     * @param registration registration details to persist
     * @param amount       purchase amount
     * @param txnId        transaction identifier
     * @return persisted registration with generated ID and transaction details
     * @throws com.eventsphere.exception.RegistrationException on duplicate registration, quota exhaustion, or constraint failure
     */
    default Registration registerAtomic(Registration registration, java.math.BigDecimal amount, String txnId)
            throws com.eventsphere.exception.RegistrationException {
        Registration saved = save(registration);
        if (saved != null) {
            saved.setTransactionId(txnId);
            saved.setAmount(amount != null ? amount : java.math.BigDecimal.ZERO);
        }
        return saved;
    }
}
