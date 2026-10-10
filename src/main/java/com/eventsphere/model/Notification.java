package com.eventsphere.model;

import java.time.LocalDateTime;

/**
 * Domain entity representing in-app notifications and alerts sent to users.
 */
public class Notification extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private Long userId;
    private Long eventId;
    private String message;
    private boolean read;

    public Notification() {
        super();
        this.read = false;
    }

    public Notification(Long id, Long userId, Long eventId, String message, boolean read) {
        super(id);
        this.userId = userId;
        this.eventId = eventId;
        this.message = message;
        this.read = read;
    }

    public Notification(Long id, Long userId, Long eventId, String message, boolean read,
                        LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.userId = userId;
        this.eventId = eventId;
        this.message = message;
        this.read = read;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public Long getEventId() {
        return eventId;
    }

    public void setEventId(Long eventId) {
        this.eventId = eventId;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public boolean isRead() {
        return read;
    }

    public void setRead(boolean read) {
        this.read = read;
    }

    @Override
    public String toString() {
        return "Notification{" +
                "id=" + getId() +
                ", userId=" + userId +
                ", eventId=" + eventId +
                ", message='" + message + '\'' +
                ", read=" + read +
                ", createdAt=" + getCreatedAt() +
                '}';
    }
}
