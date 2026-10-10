package com.eventsphere.exception;

/**
 * Base exception class for all domain and infrastructure exceptions in EventSphere.
 */
public class EventSphereException extends RuntimeException {

    public EventSphereException(String message) {
        super(message);
    }

    public EventSphereException(String message, Throwable cause) {
        super(message, cause);
    }
}
