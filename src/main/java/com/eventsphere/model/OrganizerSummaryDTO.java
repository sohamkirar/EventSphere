package com.eventsphere.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Collections;
import java.util.List;

/**
 * Data Transfer Object aggregating metrics and overview data for an Event Organizer.
 */
public class OrganizerSummaryDTO implements Serializable {

    private static final long serialVersionUID = 1L;

    private int totalEvents;
    private int confirmedAttendees;
    private int ticketsSold;
    private BigDecimal grossSales;
    private List<Event> events;
    private List<Ticket> tickets;

    public OrganizerSummaryDTO() {
        this.grossSales = BigDecimal.ZERO;
        this.events = Collections.emptyList();
        this.tickets = Collections.emptyList();
    }

    public OrganizerSummaryDTO(int totalEvents, int confirmedAttendees, int ticketsSold,
                               BigDecimal grossSales, List<Event> events, List<Ticket> tickets) {
        this.totalEvents = totalEvents;
        this.confirmedAttendees = confirmedAttendees;
        this.ticketsSold = ticketsSold;
        this.grossSales = grossSales != null ? grossSales : BigDecimal.ZERO;
        this.events = events != null ? events : Collections.emptyList();
        this.tickets = tickets != null ? tickets : Collections.emptyList();
    }

    public int getTotalEvents() {
        return totalEvents;
    }

    public void setTotalEvents(int totalEvents) {
        this.totalEvents = totalEvents;
    }

    public int getConfirmedAttendees() {
        return confirmedAttendees;
    }

    public void setConfirmedAttendees(int confirmedAttendees) {
        this.confirmedAttendees = confirmedAttendees;
    }

    public int getTicketsSold() {
        return ticketsSold;
    }

    public void setTicketsSold(int ticketsSold) {
        this.ticketsSold = ticketsSold;
    }

    public BigDecimal getGrossSales() {
        return grossSales;
    }

    public void setGrossSales(BigDecimal grossSales) {
        this.grossSales = grossSales;
    }

    public List<Event> getEvents() {
        return events;
    }

    public void setEvents(List<Event> events) {
        this.events = events;
    }

    public List<Ticket> getTickets() {
        return tickets;
    }

    public void setTickets(List<Ticket> tickets) {
        this.tickets = tickets;
    }
}
