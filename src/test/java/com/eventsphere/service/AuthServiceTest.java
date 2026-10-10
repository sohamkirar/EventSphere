package com.eventsphere.service;

import com.eventsphere.dao.UserDAO;
import com.eventsphere.exception.AuthenticationException;
import com.eventsphere.model.Role;
import com.eventsphere.model.User;
import com.eventsphere.model.UserStatus;
import com.eventsphere.util.PasswordUtil;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

public class AuthServiceTest {

    private AuthService authService;
    private User testAdmin;
    private User testOrganizer;
    private User testAttendee;
    private User testSuspended;

    @BeforeEach
    public void setUp() {
        // Prepare hashed credentials using project's PasswordUtil
        String adminHash = PasswordUtil.hashPassword("Admin@123");
        String organizerHash = PasswordUtil.hashPassword("Organizer@123");
        String attendeeHash = PasswordUtil.hashPassword("Attendee@123");

        testAdmin = new User(1L, "Amit Sharma", "admin@eventsphere.edu", adminHash, Role.ADMIN, UserStatus.ACTIVE);
        testOrganizer = new User(2L, "Rahul Mehta", "organizer@eventsphere.edu", organizerHash, Role.EVENT_ORGANIZER, UserStatus.ACTIVE);
        testAttendee = new User(3L, "Ananya Patel", "attendee@eventsphere.edu", attendeeHash, Role.ATTENDEE, UserStatus.ACTIVE);
        testSuspended = new User(4L, "Suspended User", "suspended@eventsphere.edu", adminHash, Role.ATTENDEE, UserStatus.SUSPENDED);

        // In-memory stub of UserDAO demonstrating Interface Polymorphism in tests
        UserDAO stubUserDao = new UserDAO() {
            @Override
            public Optional<User> findByEmail(String email) {
                if ("admin@eventsphere.edu".equalsIgnoreCase(email)) return Optional.of(testAdmin);
                if ("organizer@eventsphere.edu".equalsIgnoreCase(email)) return Optional.of(testOrganizer);
                if ("attendee@eventsphere.edu".equalsIgnoreCase(email)) return Optional.of(testAttendee);
                if ("suspended@eventsphere.edu".equalsIgnoreCase(email)) return Optional.of(testSuspended);
                return Optional.empty();
            }

            @Override public boolean existsByEmailAndNotId(String email, Long excludeId) { return false; }
            @Override public int countTotalUsers() { return 4; }
            @Override public int countUsersByRole(Role role) { return 1; }
            @Override public List<User> findByRole(Role role) { return List.of(); }
            @Override public boolean updateStatus(Long userId, UserStatus status) { return true; }
            @Override public boolean updatePassword(Long userId, String newHashedPassword) { return true; }
            @Override public Optional<User> findById(Long aLong) { return Optional.empty(); }
            @Override public List<User> findAll() { return List.of(); }
            @Override public User save(User entity) { return entity; }
            @Override public boolean update(User entity) { return true; }
            @Override public boolean deleteById(Long aLong) { return true; }
        };

        authService = new AuthServiceImpl(stubUserDao);
    }

    @Test
    @DisplayName("Admin user successfully authenticates and redirects to /admin/dashboard")
    public void testAdminSuccessfulLogin() {
        User user = authService.login("admin@eventsphere.edu", "Admin@123");
        assertNotNull(user);
        assertEquals(Role.ADMIN, user.getRole());
        assertEquals("/admin/dashboard", user.getRole().getDashboardUrl());
        assertNull(user.getPassword(), "Password hash must be cleared from authenticated session DTO");
    }

    @Test
    @DisplayName("Event Organizer successfully authenticates and redirects to /organizer/dashboard")
    public void testOrganizerSuccessfulLogin() {
        User user = authService.login("organizer@eventsphere.edu", "Organizer@123");
        assertNotNull(user);
        assertEquals(Role.EVENT_ORGANIZER, user.getRole());
        assertEquals("/organizer/dashboard", user.getRole().getDashboardUrl());
        assertNull(user.getPassword());
    }

    @Test
    @DisplayName("Attendee successfully authenticates and redirects to /attendee/dashboard")
    public void testAttendeeSuccessfulLogin() {
        User user = authService.login("attendee@eventsphere.edu", "Attendee@123");
        assertNotNull(user);
        assertEquals(Role.ATTENDEE, user.getRole());
        assertEquals("/attendee/dashboard", user.getRole().getDashboardUrl());
        assertNull(user.getPassword());
    }

    @Test
    @DisplayName("Invalid password throws AuthenticationException")
    public void testInvalidPasswordThrowsException() {
        assertThrows(AuthenticationException.class, () ->
                authService.login("admin@eventsphere.edu", "WrongPassword!"),
                "Invalid password must throw AuthenticationException"
        );
    }

    @Test
    @DisplayName("Non-existent email throws AuthenticationException")
    public void testNonExistentEmailThrowsException() {
        assertThrows(AuthenticationException.class, () ->
                authService.login("unknown@eventsphere.edu", "Password123"),
                "Unregistered email must throw AuthenticationException"
        );
    }

    @Test
    @DisplayName("Suspended user is blocked from authentication")
    public void testSuspendedAccountBlocked() {
        AuthenticationException ex = assertThrows(AuthenticationException.class, () ->
                authService.login("suspended@eventsphere.edu", "Admin@123")
        );
        assertTrue(ex.getMessage().contains("suspended"), "Message should mention suspended status");
    }

    @Test
    @DisplayName("Null or blank input parameters are rejected")
    public void testEmptyInputsRejected() {
        assertThrows(AuthenticationException.class, () -> authService.login("", "pass"));
        assertThrows(AuthenticationException.class, () -> authService.login(null, "pass"));
        assertThrows(AuthenticationException.class, () -> authService.login("user@mail.com", ""));
        assertThrows(AuthenticationException.class, () -> authService.login("user@mail.com", null));
    }
}
