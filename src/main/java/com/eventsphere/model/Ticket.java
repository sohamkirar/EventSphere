package com.eventsphere.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Domain entity representing a ticket tier and inventory for an event.
 */
public class Ticket extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private Long eventId;
    private String ticketType;
    private BigDecimal price;
    private Integer quantity;
    private Integer availableQuantity;

    public Ticket() {
        super();
        this.price = BigDecimal.ZERO;
        this.quantity = 0;
        this.availableQuantity = 0;
    }

    public Ticket(Long id, Long eventId, String ticketType, BigDecimal price, Integer quantity, Integer availableQuantity) {
        super(id);
        this.eventId = eventId;
        this.ticketType = ticketType;
        this.price = price;
        this.quantity = quantity;
        this.availableQuantity = availableQuantity;
    }

    public Ticket(Long id, Long eventId, String ticketType, BigDecimal price, Integer quantity, Integer availableQuantity,
                  LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.eventId = eventId;
        this.ticketType = ticketType;
        this.price = price;
        this.quantity = quantity;
        this.availableQuantity = availableQuantity;
    }

    public Long getEventId() {
        return eventId;
    }

    public void setEventId(Long eventId) {
        this.eventId = eventId;
    }

    public String getTicketType() {
        return ticketType;
    }

    public void setTicketType(String ticketType) {
        this.ticketType = ticketType;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public Integer getQuantity() {
        return quantity;
    }

    public void setQuantity(Integer quantity) {
        this.quantity = quantity;
    }

    public Integer getAvailableQuantity() {
        return availableQuantity;
    }

    public void setAvailableQuantity(Integer availableQuantity) {
        this.availableQuantity = availableQuantity;
    }

    public boolean isSoldOut() {
        return availableQuantity == null || availableQuantity <= 0;
    }

    public int getSoldQuantity() {
        int total = quantity != null ? quantity : 0;
        int avail = availableQuantity != null ? availableQuantity : 0;
        return Math.max(0, total - avail);
    }

    @Override
    public String toString() {
        return "Ticket{" +
                "id=" + getId() +
                ", eventId=" + eventId +
                ", ticketType='" + ticketType + '\'' +
                ", price=" + price +
                ", quantity=" + quantity +
                ", availableQuantity=" + availableQuantity +
                '}';
    }
}
