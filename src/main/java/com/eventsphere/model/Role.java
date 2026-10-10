package com.eventsphere.model;

/**
 * System roles defining access control levels and user responsibilities.
 */
public enum Role {
    ADMIN("Administrator"),
    EVENT_ORGANIZER("Event Organizer"),
    ATTENDEE("Attendee");

    private final String displayName;

    Role(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }

    public boolean isAdmin() {
        return this == ADMIN;
    }

    public boolean isOrganizer() {
        return this == EVENT_ORGANIZER;
    }

    public boolean isAttendee() {
        return this == ATTENDEE;
    }

    public String getDashboardUrl() {
        return switch (this) {
            case ADMIN -> "/admin/dashboard";
            case EVENT_ORGANIZER -> "/organizer/dashboard";
            case ATTENDEE -> "/attendee/dashboard";
        };
    }

    public static Role fromString(String text) {
        if (text == null) {
            return null;
        }
        String normalized = text.trim();
        if ("ORGANIZER".equalsIgnoreCase(normalized)) {
            return EVENT_ORGANIZER;
        }
        for (Role r : Role.values()) {
            if (r.name().equalsIgnoreCase(normalized)) {
                return r;
            }
        }
        throw new IllegalArgumentException("Unknown role: " + text);
    }
}
