package com.eventsphere.model;

/**
 * Lifecycle status of events in EventSphere.
 */
public enum EventStatus {
    PENDING("Pending Approval"),
    APPROVED("Approved"),
    REJECTED("Rejected"),
    COMPLETED("Completed"),
    CANCELLED("Cancelled");

    private final String displayLabel;

    EventStatus(String displayLabel) {
        this.displayLabel = displayLabel;
    }

    public String getDisplayLabel() {
        return displayLabel;
    }

    public boolean isPubliclyVisible() {
        return this == APPROVED || this == COMPLETED;
    }

    public static EventStatus fromString(String text) {
        if (text == null || text.trim().isEmpty()) {
            return PENDING;
        }
        String clean = text.trim();
        for (EventStatus s : EventStatus.values()) {
            if (s.name().equalsIgnoreCase(clean)) {
                return s;
            }
        }
        if ("under_review".equalsIgnoreCase(clean) || "under review".equalsIgnoreCase(clean)) {
            return PENDING;
        }
        throw new IllegalArgumentException("Unknown event status: " + text);
    }
}
