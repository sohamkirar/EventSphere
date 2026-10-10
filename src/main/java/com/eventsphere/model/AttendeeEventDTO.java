package com.eventsphere.model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Transfer Object representing an event in the Attendee portal with real-time status and registration eligibility.
 */
public class AttendeeEventDTO implements Serializable {

    private static final long serialVersionUID = 1L;

    private Event event;
    private boolean registered;
    private boolean openForRegistration;
    private boolean soldOut;
    private boolean underReview;
    private int totalAvailableTickets;
    private List<Ticket> tickets = new ArrayList<>();
    private Long userRegistrationId;
    private String userTicketType;

    public AttendeeEventDTO() {
    }

    public AttendeeEventDTO(Event event, boolean registered, boolean openForRegistration,
                            boolean soldOut, boolean underReview, int totalAvailableTickets,
                            List<Ticket> tickets) {
        this.event = event;
        this.registered = registered;
        this.openForRegistration = openForRegistration;
        this.soldOut = soldOut;
        this.underReview = underReview;
        this.totalAvailableTickets = totalAvailableTickets;
        this.tickets = tickets != null ? tickets : new ArrayList<>();
    }

    public Event getEvent() {
        return event;
    }

    public void setEvent(Event event) {
        this.event = event;
    }

    public boolean isRegistered() {
        return registered;
    }

    public void setRegistered(boolean registered) {
        this.registered = registered;
    }

    public boolean isOpenForRegistration() {
        return openForRegistration;
    }

    public void setOpenForRegistration(boolean openForRegistration) {
        this.openForRegistration = openForRegistration;
    }

    public boolean isSoldOut() {
        return soldOut;
    }

    public void setSoldOut(boolean soldOut) {
        this.soldOut = soldOut;
    }

    public boolean isUnderReview() {
        return underReview;
    }

    public void setUnderReview(boolean underReview) {
        this.underReview = underReview;
    }

    public int getTotalAvailableTickets() {
        return totalAvailableTickets;
    }

    public void setTotalAvailableTickets(int totalAvailableTickets) {
        this.totalAvailableTickets = totalAvailableTickets;
    }

    public List<Ticket> getTickets() {
        return tickets;
    }

    public void setTickets(List<Ticket> tickets) {
        this.tickets = tickets != null ? tickets : new ArrayList<>();
    }

    public Long getUserRegistrationId() {
        return userRegistrationId;
    }

    public void setUserRegistrationId(Long userRegistrationId) {
        this.userRegistrationId = userRegistrationId;
    }

    public String getUserTicketType() {
        return userTicketType;
    }

    public void setUserTicketType(String userTicketType) {
        this.userTicketType = userTicketType;
    }
}
