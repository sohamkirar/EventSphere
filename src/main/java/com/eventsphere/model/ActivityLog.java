package com.eventsphere.model;

import java.time.LocalDateTime;

/**
 * Domain entity representing system audit trail and user action history.
 */
public class ActivityLog extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private Long userId;
    private String action;
    private String description;
    private String userName;
    private String userEmail;

    public ActivityLog() {
        super();
    }

    public ActivityLog(Long id, Long userId, String action, String description) {
        super(id);
        this.userId = userId;
        this.action = action;
        this.description = description;
    }

    public ActivityLog(Long id, Long userId, String action, String description,
                       LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.userId = userId;
        this.action = action;
        this.description = description;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getUserEmail() {
        return userEmail;
    }

    public void setUserEmail(String userEmail) {
        this.userEmail = userEmail;
    }

    @Override
    public String toString() {
        return "ActivityLog{" +
                "id=" + getId() +
                ", userId=" + userId +
                ", action='" + action + '\'' +
                ", description='" + description + '\'' +
                ", createdAt=" + getCreatedAt() +
                '}';
    }
}
