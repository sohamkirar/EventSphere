package com.eventsphere.model;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * Presentation DTO for public event discovery, carousels, countdowns, and ticket previews.
 */
public class PublicEventDTO implements Serializable {

    private static final long serialVersionUID = 1L;

    private final Event event;
    private final List<Ticket> tickets;
    private final String category;
    private final BigDecimal minPrice;
    private final int totalAvailable;
    private final int totalCapacity;
    private final int soldCount;
    private final boolean free;

    public PublicEventDTO(Event event, List<Ticket> tickets, String category,
                          BigDecimal minPrice, int totalAvailable, int totalCapacity) {
        this.event = event;
        this.tickets = tickets != null ? tickets : new ArrayList<>();
        this.category = category != null ? category : "TECHNOLOGY";
        this.minPrice = minPrice != null ? minPrice : BigDecimal.ZERO;
        this.totalAvailable = totalAvailable;
        this.totalCapacity = totalCapacity;
        this.soldCount = Math.max(0, totalCapacity - totalAvailable);
        this.free = this.minPrice.compareTo(BigDecimal.ZERO) <= 0;
    }

    public Event getEvent() {
        return event;
    }

    public List<Ticket> getTickets() {
        return tickets;
    }

    public String getCategory() {
        return category;
    }

    public String getCategoryLabel() {
        return switch (category) {
            case "CONCERT" -> "Concerts & Music";
            case "SPORTS" -> "Sports & Arena";
            case "TECHNOLOGY" -> "Technology";
            case "EDUCATION" -> "Education";
            default -> "Featured";
        };
    }

    public BigDecimal getMinPrice() {
        return minPrice;
    }

    public int getTotalAvailable() {
        return totalAvailable;
    }

    public int getTotalCapacity() {
        return totalCapacity;
    }

    public int getSoldCount() {
        return soldCount;
    }

    public boolean isFree() {
        return free;
    }

    public boolean isSoldOut() {
        return totalCapacity > 0 && totalAvailable <= 0;
    }

    public String getMonthShort() {
        if (event == null || event.getDate() == null) return "SOON";
        return event.getDate().format(DateTimeFormatter.ofPattern("MMM", Locale.ENGLISH)).toUpperCase(Locale.ENGLISH);
    }

    public String getDayOfMonth() {
        if (event == null || event.getDate() == null) return "--";
        return String.format("%02d", event.getDate().getDayOfMonth());
    }

    public String getIsoDateTime() {
        if (event == null || event.getDate() == null) return "";
        String timeStr = (event.getTime() != null)
                ? event.getTime().format(DateTimeFormatter.ofPattern("HH:mm:ss"))
                : "18:00:00";
        return event.getDate().toString() + "T" + timeStr;
    }
}
