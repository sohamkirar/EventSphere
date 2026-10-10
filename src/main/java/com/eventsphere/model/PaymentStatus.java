package com.eventsphere.model;

/**
 * Status of financial transactions for ticket purchases.
 */
public enum PaymentStatus {
    PENDING,
    COMPLETED,
    FAILED,
    REFUNDED;

    public static PaymentStatus fromString(String text) {
        if (text == null) {
            return COMPLETED;
        }
        for (PaymentStatus s : PaymentStatus.values()) {
            if (s.name().equalsIgnoreCase(text.trim())) {
                return s;
            }
        }
        throw new IllegalArgumentException("Unknown payment status: " + text);
    }
}
