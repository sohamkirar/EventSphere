package com.eventsphere.model;

/**
 * Lifecycle status of attendee registrations.
 */
public enum RegistrationStatus {
    CONFIRMED,
    CANCELLED,
    WAITLISTED;

    public static RegistrationStatus fromString(String text) {
        if (text == null) {
            return CONFIRMED;
        }
        for (RegistrationStatus s : RegistrationStatus.values()) {
            if (s.name().equalsIgnoreCase(text.trim())) {
                return s;
            }
        }
        throw new IllegalArgumentException("Unknown registration status: " + text);
    }
}
