package com.eventsphere.exception;

/**
 * Exception thrown when a database or persistence error occurs.
 * Encapsulates lower-level SQLExceptions to preserve abstraction across layers.
 */
public class DatabaseException extends EventSphereException {

    public DatabaseException(String message) {
        super(message);
    }

    public DatabaseException(String message, Throwable cause) {
        super(message, cause);
    }
}
