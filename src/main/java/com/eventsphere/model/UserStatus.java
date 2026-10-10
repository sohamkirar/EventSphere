package com.eventsphere.model;

/**
 * Account lifecycle status for platform users.
 */
public enum UserStatus {
    ACTIVE,
    SUSPENDED,
    PENDING;

    public static UserStatus fromString(String text) {
        if (text == null) {
            return ACTIVE;
        }
        for (UserStatus s : UserStatus.values()) {
            if (s.name().equalsIgnoreCase(text.trim())) {
                return s;
            }
        }
        throw new IllegalArgumentException("Unknown user status: " + text);
    }
}
