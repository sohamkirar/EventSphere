package com.eventsphere.model;

import java.time.LocalDateTime;

/**
 * Domain entity representing system users (Admin, Event Organizer, Attendee).
 * Encapsulates credentials, roles, and account states.
 */
public class User extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private String name;
    private String email;
    private String password;
    private Role role;
    private UserStatus status;

    public User() {
        super();
        this.status = UserStatus.ACTIVE;
    }

    public User(Long id, String name, String email, String password, Role role, UserStatus status) {
        super(id);
        this.name = name;
        this.email = email;
        this.password = password;
        this.role = role;
        this.status = status;
    }

    public User(Long id, String name, String email, String password, Role role, UserStatus status,
                LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.name = name;
        this.email = email;
        this.password = password;
        this.role = role;
        this.status = status;
    }

    // Constructor without password, useful for session and display representations
    public User(Long id, String name, String email, Role role, UserStatus status) {
        super(id);
        this.name = name;
        this.email = email;
        this.role = role;
        this.status = status;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public Role getRole() {
        return role;
    }

    public void setRole(Role role) {
        this.role = role;
    }

    public UserStatus getStatus() {
        return status;
    }

    public void setStatus(UserStatus status) {
        this.status = status;
    }

    public boolean isActive() {
        return this.status == UserStatus.ACTIVE;
    }

    @Override
    public String toString() {
        return "User{" +
                "id=" + getId() +
                ", name='" + name + '\'' +
                ", email='" + email + '\'' +
                ", role=" + role +
                ", status=" + status +
                ", createdAt=" + getCreatedAt() +
                '}'; // Excludes password for security
    }
}
