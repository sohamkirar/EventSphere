package com.eventsphere.service;

import com.eventsphere.dao.UserDAO;
import com.eventsphere.dao.UserDAOImpl;
import com.eventsphere.exception.AuthenticationException;
import com.eventsphere.model.User;
import com.eventsphere.model.UserStatus;
import com.eventsphere.util.PasswordUtil;

import java.util.Optional;
import java.util.logging.Logger;

/**
 * Service implementation managing user authentication and credential security.
 */
public class AuthServiceImpl implements AuthService {

    private static final Logger LOGGER = Logger.getLogger(AuthServiceImpl.class.getName());
    private final UserDAO userDAO;

    public AuthServiceImpl() {
        this.userDAO = new UserDAOImpl();
    }

    public AuthServiceImpl(UserDAO userDAO) {
        this.userDAO = userDAO;
    }

    @Override
    public User login(String email, String rawPassword) throws AuthenticationException {
        if (email == null || email.trim().isEmpty() || rawPassword == null || rawPassword.isEmpty()) {
            throw new AuthenticationException("Email and password are required.");
        }

        String normalizedEmail = email.trim().toLowerCase();
        Optional<User> userOpt = userDAO.findByEmail(normalizedEmail);

        if (userOpt.isEmpty()) {
            LOGGER.warning("Authentication failed: User not found for email: " + normalizedEmail);
            throw new AuthenticationException("Invalid email or password.");
        }

        User user = userOpt.get();

        if (user.getStatus() != UserStatus.ACTIVE) {
            LOGGER.warning("Authentication blocked: User " + normalizedEmail + " is " + user.getStatus());
            throw new AuthenticationException("Your account is " + user.getStatus().name().toLowerCase() + ". Please contact administrator.");
        }

        boolean passwordMatches = PasswordUtil.verifyPassword(rawPassword, user.getPassword());
        if (!passwordMatches) {
            LOGGER.warning("Authentication failed: Password mismatch for user: " + normalizedEmail);
            throw new AuthenticationException("Invalid email or password.");
        }

        LOGGER.info("Authentication successful for user: " + normalizedEmail + " (Role: " + user.getRole() + ")");

        // Return safe user object with password hash erased to prevent exposure
        User safeUser = new User();
        safeUser.setId(user.getId());
        safeUser.setName(user.getName());
        safeUser.setEmail(user.getEmail());
        safeUser.setRole(user.getRole());
        safeUser.setStatus(user.getStatus());
        safeUser.setCreatedAt(user.getCreatedAt());
        safeUser.setUpdatedAt(user.getUpdatedAt());
        safeUser.setPassword(null);

        return safeUser;
    }
}
