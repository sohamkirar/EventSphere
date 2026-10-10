package com.eventsphere.exception;

/**
 * Exception thrown when event registration rules fail
 * (e.g., duplicate registration, event capacity exceeded, event not open).
 */
public class RegistrationException extends EventSphereException {

    public RegistrationException(String message) {
        super(message);
    }

    public RegistrationException(String message, Throwable cause) {
        super(message, cause);
    }
}
