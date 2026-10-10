package com.eventsphere.service;

import com.eventsphere.exception.AuthenticationException;
import com.eventsphere.model.User;

/**
 * Service contract defining authentication and session credential verification.
 */
public interface AuthService {

    /**
     * Authenticates a user with email and plain-text password.
     *
     * @param email       user email address
     * @param rawPassword plain-text candidate password
     * @return authenticated {@link User} object with sensitive password cleared
     * @throws AuthenticationException if credentials are invalid or the account is suspended
     */
    User login(String email, String rawPassword) throws AuthenticationException;
}
