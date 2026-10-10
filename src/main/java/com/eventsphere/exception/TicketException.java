package com.eventsphere.exception;

/**
 * Exception thrown when ticket management or purchase constraints are violated
 * (e.g., ticket sold out, requested quantity exceeds available quota, invalid pricing).
 */
public class TicketException extends EventSphereException {

    public TicketException(String message) {
        super(message);
    }

    public TicketException(String message, Throwable cause) {
        super(message, cause);
    }
}
