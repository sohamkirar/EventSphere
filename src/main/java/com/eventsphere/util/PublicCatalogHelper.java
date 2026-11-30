package com.eventsphere.util;

import com.eventsphere.dao.AdminStatisticsDAO;
import com.eventsphere.dao.AdminStatisticsDAOImpl;
import com.eventsphere.dao.EventDAO;
import com.eventsphere.dao.EventDAOImpl;
import com.eventsphere.dao.TicketDAO;
import com.eventsphere.dao.TicketDAOImpl;
import com.eventsphere.model.AdminStatisticsDTO;
import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;
import com.eventsphere.model.PublicEventDTO;
import com.eventsphere.model.Ticket;

import jakarta.servlet.http.HttpServletRequest;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Loads live database-driven event catalog, category groupings, and platform metrics
 * for public pages while degrading gracefully if the database is temporarily unavailable.
 */
public final class PublicCatalogHelper {

    private static final Logger LOGGER = Logger.getLogger(PublicCatalogHelper.class.getName());

    private PublicCatalogHelper() {
    }

    public static void loadHomeData(HttpServletRequest request) {
        List<PublicEventDTO> allApproved = loadApprovedCatalog();
        LocalDate today = LocalDate.now();

        List<PublicEventDTO> upcoming = new ArrayList<>();
        for (PublicEventDTO dto : allApproved) {
            if (dto.getEvent().getDate() == null || !dto.getEvent().getDate().isBefore(today)) {
                upcoming.add(dto);
            }
        }
        // If no future-dated events exist yet, show approved events so the catalog reflects real DB records
        List<PublicEventDTO> activeList = upcoming.isEmpty() ? allApproved : upcoming;

        List<PublicEventDTO> trending = new ArrayList<>(activeList);
        trending.sort(Comparator.comparingInt(PublicEventDTO::getSoldCount).reversed());

        List<PublicEventDTO> concerts = filterByCategory(activeList, "CONCERT");
        List<PublicEventDTO> sports = filterByCategory(activeList, "SPORTS");
        List<PublicEventDTO> technology = filterByCategory(activeList, "TECHNOLOGY");
        List<PublicEventDTO> education = filterByCategory(activeList, "EDUCATION");

        PublicEventDTO nextFeatured = activeList.isEmpty() ? null : activeList.get(0);

        AdminStatisticsDTO stats = loadPlatformStats();

        request.setAttribute("featuredEvents", activeList);
        request.setAttribute("upcomingEvents", activeList);
        request.setAttribute("trendingEvents", trending);
        request.setAttribute("concertEvents", concerts);
        request.setAttribute("sportsEvents", sports);
        request.setAttribute("techEvents", technology);
        request.setAttribute("educationEvents", education);
        request.setAttribute("nextFeaturedEvent", nextFeatured);
        request.setAttribute("platformStats", stats);
    }

    public static List<PublicEventDTO> loadApprovedCatalog() {
        try {
            EventDAO eventDAO = new EventDAOImpl();
            TicketDAO ticketDAO = new TicketDAOImpl();
            List<Event> approved = eventDAO.findByStatus(EventStatus.APPROVED);
            List<PublicEventDTO> result = new ArrayList<>();
            for (Event event : approved) {
                result.add(toPublicDTO(event, ticketDAO));
            }
            return result;
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Unable to load approved events from database: {0}", e.getMessage());
            return Collections.emptyList();
        }
    }

    public static Optional<PublicEventDTO> loadEventById(Long eventId) {
        if (eventId == null) return Optional.empty();
        try {
            EventDAO eventDAO = new EventDAOImpl();
            TicketDAO ticketDAO = new TicketDAOImpl();
            Optional<Event> eventOpt = eventDAO.findById(eventId);
            if (eventOpt.isEmpty()) {
                return Optional.empty();
            }
            return Optional.of(toPublicDTO(eventOpt.get(), ticketDAO));
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Unable to load event details from database: {0}", e.getMessage());
            return Optional.empty();
        }
    }

    public static AdminStatisticsDTO loadPlatformStats() {
        try {
            AdminStatisticsDAO statsDAO = new AdminStatisticsDAOImpl();
            return statsDAO.getPlatformStatistics();
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Unable to load platform statistics: {0}", e.getMessage());
            return new AdminStatisticsDTO();
        }
    }

    private static PublicEventDTO toPublicDTO(Event event, TicketDAO ticketDAO) {
        List<Ticket> tickets = Collections.emptyList();
        try {
            tickets = ticketDAO.findByEventId(event.getId());
        } catch (Exception ignored) {
        }

        BigDecimal minPrice = null;
        int available = 0;
        int capacity = 0;
        for (Ticket t : tickets) {
            if (t.getAvailableQuantity() != null) {
                available += t.getAvailableQuantity();
            }
            if (t.getQuantity() != null) {
                capacity += t.getQuantity();
            }
            if (t.getPrice() != null && (minPrice == null || t.getPrice().compareTo(minPrice) < 0)) {
                minPrice = t.getPrice();
            }
        }

        String category = classifyCategory(event);
        return new PublicEventDTO(event, tickets, category, minPrice, available, capacity);
    }

    public static String classifyCategory(Event event) {
        if (event == null) return "TECHNOLOGY";
        String haystack = (safeLower(event.getTitle()) + " " + safeLower(event.getDescription()) + " " + safeLower(event.getVenue()));

        if (containsAny(haystack, "concert", "music", "festival", "band", "dj", "symphony", "live", "tour", "gig", "acoustic", "sing", "voice")) {
            return "CONCERT";
        }
        if (containsAny(haystack, "sport", "match", "league", "championship", "cup", "basketball", "football", "cricket", "tennis", "marathon", "stadium", "arena", "tournament")) {
            return "SPORTS";
        }
        if (containsAny(haystack, "workshop", "seminar", "lecture", "academic", "university", "college", "campus", "bootcamp", "education", "study", "training", "research", "graduation")) {
            return "EDUCATION";
        }
        if (containsAny(haystack, "tech", "ai", "robotics", "software", "cloud", "cyber", "hackathon", "developer", "data", "summit", "conference", "expo", "innovation")) {
            return "TECHNOLOGY";
        }
        return "TECHNOLOGY";
    }

    private static List<PublicEventDTO> filterByCategory(List<PublicEventDTO> list, String category) {
        List<PublicEventDTO> filtered = new ArrayList<>();
        for (PublicEventDTO dto : list) {
            if (category.equals(dto.getCategory())) {
                filtered.add(dto);
            }
        }
        return filtered;
    }

    private static String safeLower(String val) {
        return val != null ? val.toLowerCase(Locale.ENGLISH) : "";
    }

    private static boolean containsAny(String text, String... keywords) {
        for (String kw : keywords) {
            if (text.contains(kw)) return true;
        }
        return false;
    }
}
