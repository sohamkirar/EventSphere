package com.eventsphere.model;

import java.time.LocalDateTime;

/**
 * Domain entity representing an attendee registration for an event.
 */
public class Registration extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private Long eventId;
    private Long attendeeId;
    private Long ticketId;
    private LocalDateTime registrationDate;
    private RegistrationStatus status;

    // Join / display convenience fields
    private String eventTitle;
    private String attendeeName;
    private String attendeeEmail;
    private String ticketType;
    private java.math.BigDecimal amount;
    private String transactionId;

    public Registration() {
        super();
        this.status = RegistrationStatus.CONFIRMED;
        this.registrationDate = LocalDateTime.now();
        this.amount = java.math.BigDecimal.ZERO;
    }

    public Registration(Long id, Long eventId, Long attendeeId, Long ticketId,
                        LocalDateTime registrationDate, RegistrationStatus status) {
        super(id);
        this.eventId = eventId;
        this.attendeeId = attendeeId;
        this.ticketId = ticketId;
        this.registrationDate = registrationDate;
        this.status = status;
    }

    public Registration(Long id, Long eventId, Long attendeeId, Long ticketId,
                        LocalDateTime registrationDate, RegistrationStatus status,
                        LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.eventId = eventId;
        this.attendeeId = attendeeId;
        this.ticketId = ticketId;
        this.registrationDate = registrationDate;
        this.status = status;
    }

    public Long getEventId() {
        return eventId;
    }

    public void setEventId(Long eventId) {
        this.eventId = eventId;
    }

    public Long getAttendeeId() {
        return attendeeId;
    }

    public void setAttendeeId(Long attendeeId) {
        this.attendeeId = attendeeId;
    }

    public Long getTicketId() {
        return ticketId;
    }

    public void setTicketId(Long ticketId) {
        this.ticketId = ticketId;
    }

    public LocalDateTime getRegistrationDate() {
        return registrationDate;
    }

    public void setRegistrationDate(LocalDateTime registrationDate) {
        this.registrationDate = registrationDate;
    }

    public RegistrationStatus getStatus() {
        return status;
    }

    public void setStatus(RegistrationStatus status) {
        this.status = status;
    }

    public String getEventTitle() {
        return eventTitle;
    }

    public void setEventTitle(String eventTitle) {
        this.eventTitle = eventTitle;
    }

    public String getAttendeeName() {
        return attendeeName;
    }

    public void setAttendeeName(String attendeeName) {
        this.attendeeName = attendeeName;
    }

    public String getAttendeeEmail() {
        return attendeeEmail;
    }

    public void setAttendeeEmail(String attendeeEmail) {
        this.attendeeEmail = attendeeEmail;
    }

    public String getTicketType() {
        return ticketType;
    }

    public void setTicketType(String ticketType) {
        this.ticketType = ticketType;
    }

    public java.math.BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(java.math.BigDecimal amount) {
        this.amount = amount;
    }

    public String getTransactionId() {
        return transactionId;
    }

    public void setTransactionId(String transactionId) {
        this.transactionId = transactionId;
    }

    public boolean isConfirmed() {
        return this.status == RegistrationStatus.CONFIRMED;
    }

    @Override
    public String toString() {
        return "Registration{" +
                "id=" + getId() +
                ", eventId=" + eventId +
                ", attendeeId=" + attendeeId +
                ", ticketId=" + ticketId +
                ", status=" + status +
                ", registrationDate=" + registrationDate +
                '}';
    }
}
