package com.eventsphere.dao;

import com.eventsphere.model.Role;
import com.eventsphere.model.User;
import com.eventsphere.model.UserStatus;

import java.util.List;
import java.util.Optional;

/**
 * Data Access Object interface for user identity management.
 */
public interface UserDAO extends GenericDAO<User, Long> {

    /**
     * Finds a user by their unique email address.
     *
     * @param email unique email address
     * @return Optional containing the User if found, empty otherwise
     */
    Optional<User> findByEmail(String email);

    /**
     * Retrieves all users matching a specified role.
     *
     * @param role role to filter by
     * @return list of matching users
     */
    List<User> findByRole(Role role);

    /**
     * Updates an account's active status.
     *
     * @param userId user identifier
     * @param status new status
     * @return true if updated, false otherwise
     */
    boolean updateStatus(Long userId, UserStatus status);

    /**
     * Updates a user's password hash.
     *
     * @param userId            user identifier
     * @param newHashedPassword salted password hash
     * @return true if updated, false otherwise
     */
    boolean updatePassword(Long userId, String newHashedPassword);

    /**
     * Returns the total count of registered users.
     *
     * @return total user count
     */
    int countTotalUsers();

    /**
     * Returns the total count of users with a specific role.
     *
     * @param role user role
     * @return matching user count
     */
    int countUsersByRole(Role role);

    /**
     * Checks if an email is already registered to another user.
     *
     * @param email     email to check
     * @param excludeId user ID to exclude (null when adding a new user)
     * @return true if email exists for another user, false otherwise
     */
    boolean existsByEmailAndNotId(String email, Long excludeId);
}
