package com.eventsphere.exception;

/**
 * Exception thrown when authentication or authorization operations fail
 * (e.g., invalid credentials, suspended account, insufficient role permissions).
 */
public class AuthenticationException extends EventSphereException {

    public AuthenticationException(String message) {
        super(message);
    }

    public AuthenticationException(String message, Throwable cause) {
        super(message, cause);
    }
}
