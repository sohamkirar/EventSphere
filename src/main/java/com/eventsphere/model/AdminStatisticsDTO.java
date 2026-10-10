package com.eventsphere.model;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * Data Transfer Object aggregating platform metrics and administrative statistics.
 */
public class AdminStatisticsDTO implements Serializable {

    private static final long serialVersionUID = 1L;

    private int totalUsers;
    private int totalOrganizers;
    private int totalAttendees;
    private int totalEvents;
    private int pendingEvents;
    private int approvedEvents;
    private int rejectedEvents;
    private int totalRegistrations;
    private int totalTicketsSold;
    private BigDecimal totalRevenue;

    public AdminStatisticsDTO() {
        this.totalRevenue = BigDecimal.ZERO;
    }

    public int getTotalUsers() {
        return totalUsers;
    }

    public void setTotalUsers(int totalUsers) {
        this.totalUsers = totalUsers;
    }

    public int getTotalOrganizers() {
        return totalOrganizers;
    }

    public void setTotalOrganizers(int totalOrganizers) {
        this.totalOrganizers = totalOrganizers;
    }

    public int getTotalAttendees() {
        return totalAttendees;
    }

    public void setTotalAttendees(int totalAttendees) {
        this.totalAttendees = totalAttendees;
    }

    public int getTotalEvents() {
        return totalEvents;
    }

    public void setTotalEvents(int totalEvents) {
        this.totalEvents = totalEvents;
    }

    public int getPendingEvents() {
        return pendingEvents;
    }

    public void setPendingEvents(int pendingEvents) {
        this.pendingEvents = pendingEvents;
    }

    public int getApprovedEvents() {
        return approvedEvents;
    }

    public void setApprovedEvents(int approvedEvents) {
        this.approvedEvents = approvedEvents;
    }

    public int getRejectedEvents() {
        return rejectedEvents;
    }

    public void setRejectedEvents(int rejectedEvents) {
        this.rejectedEvents = rejectedEvents;
    }

    public int getTotalRegistrations() {
        return totalRegistrations;
    }

    public void setTotalRegistrations(int totalRegistrations) {
        this.totalRegistrations = totalRegistrations;
    }

    public int getTotalTicketsSold() {
        return totalTicketsSold;
    }

    public void setTotalTicketsSold(int totalTicketsSold) {
        this.totalTicketsSold = totalTicketsSold;
    }

    public BigDecimal getTotalRevenue() {
        return totalRevenue;
    }

    public void setTotalRevenue(BigDecimal totalRevenue) {
        this.totalRevenue = totalRevenue;
    }
}
