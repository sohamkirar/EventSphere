package com.eventsphere.exception;

/**
 * Exception thrown when event business rules are violated
 * (e.g., modifying completed events, invalid scheduling, unapproved publishing).
 */
public class EventException extends EventSphereException {

    public EventException(String message) {
        super(message);
    }

    public EventException(String message, Throwable cause) {
        super(message, cause);
    }
}
