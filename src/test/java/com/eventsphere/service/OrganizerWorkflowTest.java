package com.eventsphere.service;

import com.eventsphere.dao.*;
import com.eventsphere.exception.EventException;
import com.eventsphere.model.*;
import com.eventsphere.util.DBConnection;
import org.junit.jupiter.api.Assumptions;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit and integration tests for Organizer workflow requirements:
 * 1. Organizer can access details for their own event.
 * 2. Organizer cannot access another organizer's event.
 * 3. Organizer cannot approve an event.
 * 4. Event details load correctly (tickets, quotas, attendee count).
 * 5. Event creation defaults to PENDING status.
 * 6. Deleting ticket tier with sold units is strictly prevented.
 */
public class OrganizerWorkflowTest {

    private static boolean dbAvailable = false;

    private EventService eventService;
    private Event mockEvent1;
    private Event mockEvent2;
    private Ticket mockTicket1;
    private Ticket mockTicket2;
    private Registration mockRegistration;

    @BeforeAll
    public static void checkDatabase() {
        dbAvailable = DBConnection.testConnection();
    }

    @BeforeEach
    public void setUp() {
        // Prepare mock events owned by Organizer ID 2L
        mockEvent1 = new Event(
                1L,
                "Annual University Tech Symposium 2026",
                "Flagship engineering and research conference.",
                LocalDate.of(2026, 11, 15),
                LocalTime.of(9, 30),
                "Main Auditorium, North Campus",
                2L,
                EventStatus.APPROVED,
                null,
                null
        );
        mockEvent1.setOrganizerName("Rahul Mehta");
        mockEvent1.setOrganizerEmail("organizer@eventsphere.edu");

        // Prepare mock event owned by another Organizer ID 99L
        mockEvent2 = new Event(
                2L,
                "Other Organizer Private Event",
                "Private workshop for restricted lab.",
                LocalDate.of(2026, 12, 1),
                LocalTime.of(14, 0),
                "Lab 4B",
                99L,
                EventStatus.PENDING,
                null,
                null
        );

        // Prepare mock tickets
        mockTicket1 = new Ticket(1L, 1L, "General Admission", new BigDecimal("25.00"), 100, 95); // 5 sold
        mockTicket2 = new Ticket(2L, 1L, "VIP Pass", new BigDecimal("75.00"), 20, 20); // 0 sold

        // Prepare mock registration
        mockRegistration = new Registration(1L, 1L, 3L, 1L, LocalDateTime.now(), RegistrationStatus.CONFIRMED);

        // In-memory stub DAOs implementing polymorphic contracts
        EventDAO stubEventDao = new EventDAO() {
            private final Map<Long, Event> store = new HashMap<>();
            {
                store.put(mockEvent1.getId(), mockEvent1);
                store.put(mockEvent2.getId(), mockEvent2);
            }

            @Override
            public Optional<Event> findById(Long id) {
                return Optional.ofNullable(store.get(id));
            }

            @Override
            public List<Event> findAll() {
                return new ArrayList<>(store.values());
            }

            @Override
            public Event save(Event entity) {
                entity.setId((long) (store.size() + 1));
                store.put(entity.getId(), entity);
                return entity;
            }

            @Override
            public boolean update(Event entity) {
                store.put(entity.getId(), entity);
                return true;
            }

            @Override
            public boolean deleteById(Long id) {
                return store.remove(id) != null;
            }

            @Override
            public List<Event> findByOrganizerId(Long organizerId) {
                List<Event> list = new ArrayList<>();
                for (Event e : store.values()) {
                    if (organizerId.equals(e.getOrganizerId())) list.add(e);
                }
                return list;
            }

            @Override
            public List<Event> findByStatus(EventStatus status) {
                List<Event> list = new ArrayList<>();
                for (Event e : store.values()) {
                    if (status.equals(e.getStatus())) list.add(e);
                }
                return list;
            }

            @Override
            public boolean updateStatus(Long eventId, EventStatus status) {
                Event e = store.get(eventId);
                if (e != null) {
                    e.setStatus(status);
                    return true;
                }
                return false;
            }

            @Override public int countTotalEvents() { return store.size(); }
            @Override public int countEventsByStatus(EventStatus status) { return findByStatus(status).size(); }
            @Override public List<Event> findUpcomingApprovedEvents() { return List.of(); }
            @Override public List<Event> findRecentEvents(int limit) { return List.of(); }
        };

        TicketDAO stubTicketDao = new TicketDAO() {
            private final Map<Long, Ticket> store = new HashMap<>();
            {
                store.put(mockTicket1.getId(), mockTicket1);
                store.put(mockTicket2.getId(), mockTicket2);
            }

            @Override
            public Optional<Ticket> findById(Long id) {
                return Optional.ofNullable(store.get(id));
            }

            @Override
            public List<Ticket> findAll() {
                return new ArrayList<>(store.values());
            }

            @Override
            public Ticket save(Ticket entity) {
                entity.setId((long) (store.size() + 1));
                store.put(entity.getId(), entity);
                return entity;
            }

            @Override
            public boolean update(Ticket entity) {
                store.put(entity.getId(), entity);
                return true;
            }

            @Override
            public boolean deleteById(Long id) {
                return store.remove(id) != null;
            }

            @Override
            public List<Ticket> findByEventId(Long eventId) {
                List<Ticket> list = new ArrayList<>();
                for (Ticket t : store.values()) {
                    if (eventId.equals(t.getEventId())) list.add(t);
                }
                return list;
            }

            @Override
            public boolean decreaseAvailableQuantity(Long ticketId, int count) { return true; }

            @Override
            public boolean increaseAvailableQuantity(Long ticketId, int count) { return true; }
        };

        RegistrationDAO stubRegDao = new RegistrationDAO() {
            @Override
            public List<Registration> findByEventId(Long eventId) {
                if (Long.valueOf(1L).equals(eventId)) {
                    return List.of(mockRegistration);
                }
                return List.of();
            }

            @Override public List<Registration> findByAttendeeId(Long attendeeId) { return List.of(); }
            @Override public Optional<Registration> findByEventAndAttendee(Long eventId, Long attendeeId) { return Optional.empty(); }
            @Override public boolean updateStatus(Long registrationId, RegistrationStatus status) { return true; }
            @Override public int countTotalRegistrations() { return 1; }
            @Override public int countTotalTicketsSold() { return 1; }
            @Override public Optional<Registration> findById(Long aLong) { return Optional.empty(); }
            @Override public List<Registration> findAll() { return List.of(); }
            @Override public Registration save(Registration entity) { return entity; }
            @Override public boolean update(Registration entity) { return true; }
            @Override public boolean deleteById(Long aLong) { return true; }
        };

        ActivityLogDAO stubLogDao = new ActivityLogDAO() {
            @Override public void log(Long userId, String action, String description) {}
            @Override public List<ActivityLog> findRecent(int limit) { return List.of(); }
            @Override public List<ActivityLog> findPaginated(int offset, int limit) { return List.of(); }
            @Override public int countTotalLogs() { return 0; }
            @Override public Optional<ActivityLog> findById(Long id) { return Optional.empty(); }
            @Override public List<ActivityLog> findAll() { return List.of(); }
            @Override public ActivityLog save(ActivityLog entity) { return entity; }
            @Override public boolean update(ActivityLog entity) { return true; }
            @Override public boolean deleteById(Long id) { return true; }
        };

        eventService = new EventServiceImpl(stubEventDao, stubTicketDao, stubRegDao, stubLogDao);
    }

    @Test
    @DisplayName("Organizer can successfully access details for their own event")
    public void testOrganizerCanAccessOwnEvent() throws EventException {
        Long organizerId = 2L;
        Long eventId = 1L;

        Event event = eventService.getOrganizerEvent(eventId, organizerId);

        assertNotNull(event, "Event should not be null");
        assertEquals(eventId, event.getId());
        assertEquals("Annual University Tech Symposium 2026", event.getTitle());
        assertEquals(organizerId, event.getOrganizerId());
        assertEquals(EventStatus.APPROVED, event.getStatus());
        assertEquals("Main Auditorium, North Campus", event.getVenue());
        assertEquals("organizer@eventsphere.edu", event.getOrganizerEmail());
    }

    @Test
    @DisplayName("Organizer cannot access an event owned by another organizer")
    public void testOrganizerCannotAccessOtherOrganizerEvent() {
        Long organizerId = 2L;
        Long otherEventId = 2L; // Owned by 99L

        EventException exception = assertThrows(EventException.class, () ->
                eventService.getOrganizerEvent(otherEventId, organizerId)
        );

        assertTrue(exception.getMessage().contains("Access denied") ||
                exception.getMessage().contains("permission"),
                "Exception message should clearly indicate unauthorized access");
    }

    @Test
    @DisplayName("Organizer is strictly forbidden from approving an event")
    public void testOrganizerCannotApproveEvent() {
        Long organizerId = 2L;
        Long eventId = 1L;

        EventException exception = assertThrows(EventException.class, () ->
                eventService.attemptOrganizerApproval(eventId, organizerId)
        );

        assertTrue(exception.getMessage().toLowerCase().contains("not authorized") ||
                exception.getMessage().toLowerCase().contains("only administrators"),
                "Exception must explicitly clarify only administrators can approve events");
    }

    @Test
    @DisplayName("Event details, ticket tiers, and confirmed attendee counts load correctly")
    public void testEventDetailsLoadCorrectly() throws EventException {
        Long organizerId = 2L;
        Long eventId = 1L;

        Event event = eventService.getOrganizerEvent(eventId, organizerId);
        assertNotNull(event);
        assertEquals(LocalDate.of(2026, 11, 15), event.getDate());
        assertEquals(LocalTime.of(9, 30), event.getTime());

        List<Ticket> tickets = eventService.getEventTickets(eventId, organizerId);
        assertNotNull(tickets);
        assertEquals(2, tickets.size());

        Ticket general = tickets.stream().filter(t -> "General Admission".equals(t.getTicketType())).findFirst().orElse(null);
        assertNotNull(general);
        assertEquals(new BigDecimal("25.00"), general.getPrice());
        assertEquals(100, general.getQuantity());
        assertEquals(95, general.getAvailableQuantity());
        assertEquals(5, general.getSoldQuantity());

        int attendeeCount = eventService.getConfirmedAttendeeCount(eventId, organizerId);
        assertEquals(1, attendeeCount, "Confirmed attendee count must match confirmed registrations");
    }

    @Test
    @DisplayName("Creating a new event defaults to PENDING approval status")
    public void testCreateEventDefaultsToPending() throws EventException {
        Long organizerId = 2L;
        Event created = eventService.createEvent(
                "Autonomous Robotics Showcase",
                "Annual showcase of robotics lab designs.",
                LocalDate.of(2026, 12, 10),
                LocalTime.of(10, 0),
                "Robotics Arena, Building C",
                organizerId
        );

        assertNotNull(created);
        assertNotNull(created.getId());
        assertEquals("Autonomous Robotics Showcase", created.getTitle());
        assertEquals(EventStatus.PENDING, created.getStatus(), "Newly created events must default to PENDING");
        assertEquals(organizerId, created.getOrganizerId());
    }

    @Test
    @DisplayName("Organizer cannot delete a ticket tier that has sold tickets")
    public void testOrganizerCannotDeleteSoldTicket() {
        Long organizerId = 2L;
        Long eventId = 1L;
        Long soldTicketId = 1L; // 5 tickets sold

        EventException exception = assertThrows(EventException.class, () ->
                eventService.deleteTicketTier(soldTicketId, eventId, organizerId)
        );

        assertTrue(exception.getMessage().toLowerCase().contains("already been booked") ||
                exception.getMessage().toLowerCase().contains("sold"),
                "Exception message must prevent deleting tiers with booked tickets");
    }

    @Test
    @DisplayName("Organizer can delete an unsold ticket tier")
    public void testOrganizerCanDeleteUnsoldTicket() throws EventException {
        Long organizerId = 2L;
        Long eventId = 1L;
        Long unsoldTicketId = 2L; // 0 sold (20 quantity, 20 available)

        boolean result = eventService.deleteTicketTier(unsoldTicketId, eventId, organizerId);
        assertTrue(result, "Deleting unsold ticket tier must succeed");
    }

    @Test
    @DisplayName("Validation prevents negative ticket prices and invalid quotas")
    public void testTicketTierValidation() {
        Long organizerId = 2L;
        Long eventId = 1L;

        assertThrows(EventException.class, () ->
                eventService.addTicketTier(eventId, organizerId, "Invalid Tier", new BigDecimal("-10.00"), 50)
        );

        assertThrows(EventException.class, () ->
                eventService.addTicketTier(eventId, organizerId, "Zero Quota", new BigDecimal("10.00"), 0)
        );

        assertThrows(EventException.class, () ->
                eventService.addTicketTier(eventId, organizerId, "", new BigDecimal("10.00"), 10)
        );
    }

    @Test
    @DisplayName("Live database check for Organizer module if database is available")
    public void testLiveOrganizerQueriesIfDbAvailable() {
        Assumptions.assumeTrue(dbAvailable, "Database required for live DAO test");

        EventDAO liveEventDao = new EventDAOImpl();
        TicketDAO liveTicketDao = new TicketDAOImpl();
        RegistrationDAO liveRegDao = new RegistrationDAOImpl();

        List<Event> organizerEvents = liveEventDao.findByOrganizerId(2L);
        assertNotNull(organizerEvents, "Organizer events list should not be null");
        assertFalse(organizerEvents.isEmpty(), "Organizer ID 2 should have seeded events");

        Long eventId = organizerEvents.get(0).getId();
        List<Ticket> tickets = liveTicketDao.findByEventId(eventId);
        assertNotNull(tickets, "Tickets list should not be null");

        List<Registration> regs = liveRegDao.findByEventId(eventId);
        assertNotNull(regs, "Registrations list should not be null");
    }
}
