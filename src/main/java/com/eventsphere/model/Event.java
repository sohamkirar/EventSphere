package com.eventsphere.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * Domain entity representing an event managed within the system.
 */
public class Event extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private String title;
    private String description;
    private LocalDate date;
    private LocalTime time;
    private String venue;
    private Long organizerId;
    private String organizerName; // Descriptive join field
    private String organizerEmail; // Descriptive join field
    private EventStatus status;

    public Event() {
        super();
        this.status = EventStatus.PENDING;
    }

    public Event(Long id, String title, String description, LocalDate date, LocalTime time,
                 String venue, Long organizerId, EventStatus status) {
        super(id);
        this.title = title;
        this.description = description;
        this.date = date;
        this.time = time;
        this.venue = venue;
        this.organizerId = organizerId;
        this.status = status;
    }

    public Event(Long id, String title, String description, LocalDate date, LocalTime time,
                 String venue, Long organizerId, EventStatus status,
                 LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.title = title;
        this.description = description;
        this.date = date;
        this.time = time;
        this.venue = venue;
        this.organizerId = organizerId;
        this.status = status;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public LocalDate getDate() {
        return date;
    }

    public LocalDate getEventDate() {
        return date;
    }

    public void setDate(LocalDate date) {
        this.date = date;
    }

    public LocalTime getTime() {
        return time;
    }

    public void setTime(LocalTime time) {
        this.time = time;
    }

    public String getVenue() {
        return venue;
    }

    public void setVenue(String venue) {
        this.venue = venue;
    }

    public Long getOrganizerId() {
        return organizerId;
    }

    public void setOrganizerId(Long organizerId) {
        this.organizerId = organizerId;
    }

    public String getOrganizerName() {
        return organizerName;
    }

    public void setOrganizerName(String organizerName) {
        this.organizerName = organizerName;
    }

    public String getOrganizerEmail() {
        return organizerEmail;
    }

    public void setOrganizerEmail(String organizerEmail) {
        this.organizerEmail = organizerEmail;
    }

    public EventStatus getStatus() {
        return status;
    }

    public void setStatus(EventStatus status) {
        this.status = status;
    }

    public boolean isApproved() {
        return this.status == EventStatus.APPROVED;
    }

    @Override
    public String toString() {
        return "Event{" +
                "id=" + getId() +
                ", title='" + title + '\'' +
                ", date=" + date +
                ", time=" + time +
                ", venue='" + venue + '\'' +
                ", organizerId=" + organizerId +
                ", status=" + status +
                ", createdAt=" + getCreatedAt() +
                '}';
    }
}
