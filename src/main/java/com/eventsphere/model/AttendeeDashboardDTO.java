package com.eventsphere.model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Transfer Object encapsulating dynamic telemetry, event catalog, and registrations
 * for the Attendee Portal.
 */
public class AttendeeDashboardDTO implements Serializable {

    private static final long serialVersionUID = 1L;

    private List<AttendeeEventDTO> upcomingEvents = new ArrayList<>();
    private List<Registration> registrations = new ArrayList<>();
    private List<Notification> notifications = new ArrayList<>();
    private int confirmedCount;
    private int unreadNotificationsCount;

    public AttendeeDashboardDTO() {
    }

    public AttendeeDashboardDTO(List<AttendeeEventDTO> upcomingEvents,
                                List<Registration> registrations,
                                List<Notification> notifications,
                                int confirmedCount,
                                int unreadNotificationsCount) {
        this.upcomingEvents = upcomingEvents != null ? upcomingEvents : new ArrayList<>();
        this.registrations = registrations != null ? registrations : new ArrayList<>();
        this.notifications = notifications != null ? notifications : new ArrayList<>();
        this.confirmedCount = confirmedCount;
        this.unreadNotificationsCount = unreadNotificationsCount;
    }

    public List<AttendeeEventDTO> getUpcomingEvents() {
        return upcomingEvents;
    }

    public void setUpcomingEvents(List<AttendeeEventDTO> upcomingEvents) {
        this.upcomingEvents = upcomingEvents != null ? upcomingEvents : new ArrayList<>();
    }

    public List<Registration> getRegistrations() {
        return registrations;
    }

    public void setRegistrations(List<Registration> registrations) {
        this.registrations = registrations != null ? registrations : new ArrayList<>();
    }

    public List<Notification> getNotifications() {
        return notifications;
    }

    public void setNotifications(List<Notification> notifications) {
        this.notifications = notifications != null ? notifications : new ArrayList<>();
    }

    public int getConfirmedCount() {
        return confirmedCount;
    }

    public void setConfirmedCount(int confirmedCount) {
        this.confirmedCount = confirmedCount;
    }

    public int getUnreadNotificationsCount() {
        return unreadNotificationsCount;
    }

    public void setUnreadNotificationsCount(int unreadNotificationsCount) {
        this.unreadNotificationsCount = unreadNotificationsCount;
    }
}
