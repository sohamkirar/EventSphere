package com.eventsphere.service;

import com.eventsphere.dao.*;
import com.eventsphere.exception.EventException;
import com.eventsphere.exception.RegistrationException;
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
 * Integration and unit test suite verifying:
 * 1. Administrator approval updates persisted event status in database.
 * 2. Attendee dashboard immediately synchronizes:
 *    - PENDING events display as under review / unavailable.
 *    - APPROVED events with quota display as open for registration.
 * 3. Registered events display as registered.
 * 4. Duplicate registrations are strictly prevented.
 * 5. Pending and rejected events cannot be registered.
 */
public class AttendeeApprovalSyncTest {

    private static boolean dbAvailable = false;

    private EventService eventService;
    private AttendeeService attendeeService;

    private Event mockSymposium; // Approved, registered by user 3
    private Event mockHackathon; // Initially PENDING, then approved
    private Ticket mockTicket1;  // Symposium VIP ticket
    private Ticket mockTicket2;  // Hackathon Participant ticket
    private Registration mockSymposiumReg; // Existing registration for user 3
    private Long attendeeId = 3L;

    @BeforeAll
    public static void checkDatabase() {
        dbAvailable = DBConnection.testConnection();
    }

    @BeforeEach
    public void setUp() {
        mockSymposium = new Event(
                1L,
                "Annual University Tech Symposium 2026",
                "Flagship engineering and research conference.",
                LocalDate.of(2026, 11, 15),
                LocalTime.of(9, 30),
                "Grand Auditorium Hall A",
                2L,
                EventStatus.APPROVED,
                null,
                null
        );

        mockHackathon = new Event(
                2L,
                "Campus Hackathon & AI Sprint",
                "48-hour student hackathon focusing on autonomous agents.",
                LocalDate.of(2026, 11, 20),
                LocalTime.of(10, 0),
                "Innovation Lab Complex",
                2L,
                EventStatus.PENDING, // Initially PENDING
                null,
                null
        );

        mockTicket1 = new Ticket(1L, 1L, "VIP Pass", new BigDecimal("50.00"), 50, 49);
        mockTicket2 = new Ticket(2L, 2L, "General Pass", BigDecimal.ZERO, 100, 100);

        mockSymposiumReg = new Registration(1L, 1L, attendeeId, 1L, LocalDateTime.now(), RegistrationStatus.CONFIRMED);
        mockSymposiumReg.setEventTitle(mockSymposium.getTitle());
        mockSymposiumReg.setTicketType(mockTicket1.getTicketType());

        // In-memory persistent stores simulating MySQL tables
        Map<Long, Event> eventStore = new HashMap<>();
        eventStore.put(mockSymposium.getId(), mockSymposium);
        eventStore.put(mockHackathon.getId(), mockHackathon);

        Map<Long, Ticket> ticketStore = new HashMap<>();
        ticketStore.put(mockTicket1.getId(), mockTicket1);
        ticketStore.put(mockTicket2.getId(), mockTicket2);

        Map<Long, Registration> regStore = new HashMap<>();
        regStore.put(mockSymposiumReg.getId(), mockSymposiumReg);

        List<Notification> notifStore = new ArrayList<>();

        EventDAO stubEventDao = new EventDAO() {
            @Override public Optional<Event> findById(Long id) { return Optional.ofNullable(eventStore.get(id)); }
            @Override public List<Event> findAll() { return new ArrayList<>(eventStore.values()); }
            @Override public Event save(Event entity) { eventStore.put(entity.getId(), entity); return entity; }
            @Override public boolean update(Event entity) { eventStore.put(entity.getId(), entity); return true; }
            @Override public boolean deleteById(Long id) { return eventStore.remove(id) != null; }
            @Override public List<Event> findByStatus(EventStatus status) {
                return eventStore.values().stream().filter(e -> e.getStatus() == status).toList();
            }
            @Override public List<Event> findByOrganizerId(Long organizerId) {
                return eventStore.values().stream().filter(e -> organizerId.equals(e.getOrganizerId())).toList();
            }
            @Override public List<Event> findUpcomingApprovedEvents() {
                return eventStore.values().stream().filter(e -> e.getStatus() == EventStatus.APPROVED).toList();
            }
            @Override public boolean updateStatus(Long eventId, EventStatus status) {
                Event e = eventStore.get(eventId);
                if (e != null) {
                    e.setStatus(status);
                    return true;
                }
                return false;
            }
            @Override public int countTotalEvents() { return eventStore.size(); }
            @Override public int countEventsByStatus(EventStatus status) { return findByStatus(status).size(); }
            @Override public List<Event> findRecentEvents(int limit) { return new ArrayList<>(eventStore.values()); }
        };

        TicketDAO stubTicketDao = new TicketDAO() {
            @Override public Optional<Ticket> findById(Long id) { return Optional.ofNullable(ticketStore.get(id)); }
            @Override public List<Ticket> findAll() { return new ArrayList<>(ticketStore.values()); }
            @Override public Ticket save(Ticket entity) { ticketStore.put(entity.getId(), entity); return entity; }
            @Override public boolean update(Ticket entity) { ticketStore.put(entity.getId(), entity); return true; }
            @Override public boolean deleteById(Long id) { return ticketStore.remove(id) != null; }
            @Override public List<Ticket> findByEventId(Long eventId) {
                return ticketStore.values().stream().filter(t -> eventId.equals(t.getEventId())).toList();
            }
            @Override public boolean decreaseAvailableQuantity(Long ticketId, int count) {
                Ticket t = ticketStore.get(ticketId);
                if (t != null && t.getAvailableQuantity() >= count) {
                    t.setAvailableQuantity(t.getAvailableQuantity() - count);
                    return true;
                }
                return false;
            }
            @Override public boolean increaseAvailableQuantity(Long ticketId, int count) {
                Ticket t = ticketStore.get(ticketId);
                if (t != null) {
                    t.setAvailableQuantity(t.getAvailableQuantity() + count);
                    return true;
                }
                return false;
            }
        };

        RegistrationDAO stubRegDao = new RegistrationDAO() {
            @Override public Optional<Registration> findById(Long id) { return Optional.ofNullable(regStore.get(id)); }
            @Override public List<Registration> findAll() { return new ArrayList<>(regStore.values()); }
            @Override public Registration save(Registration entity) {
                entity.setId((long) (regStore.size() + 1));
                regStore.put(entity.getId(), entity);
                return entity;
            }
            @Override public boolean update(Registration entity) { regStore.put(entity.getId(), entity); return true; }
            @Override public boolean deleteById(Long id) { return regStore.remove(id) != null; }
            @Override public List<Registration> findByAttendeeId(Long attId) {
                return regStore.values().stream().filter(r -> attId.equals(r.getAttendeeId())).toList();
            }
            @Override public List<Registration> findByEventId(Long evId) {
                return regStore.values().stream().filter(r -> evId.equals(r.getEventId())).toList();
            }
            @Override public Optional<Registration> findByEventAndAttendee(Long evId, Long attId) {
                return regStore.values().stream()
                        .filter(r -> evId.equals(r.getEventId()) && attId.equals(r.getAttendeeId()))
                        .findFirst();
            }
            @Override public boolean updateStatus(Long registrationId, RegistrationStatus status) { return true; }
            @Override public int countTotalRegistrations() { return regStore.size(); }
            @Override public int countTotalTicketsSold() { return regStore.size(); }
            @Override
            public Registration registerAtomic(Registration entity, BigDecimal amount, String txnId) throws RegistrationException {
                if (findByEventAndAttendee(entity.getEventId(), entity.getAttendeeId()).isPresent()) {
                    throw new RegistrationException("You are already registered for this event.");
                }
                boolean dec = stubTicketDao.decreaseAvailableQuantity(entity.getTicketId(), 1);
                if (!dec) {
                    throw new RegistrationException("Selected ticket tier is sold out.");
                }
                Registration saved = save(entity);
                saved.setTransactionId(txnId);
                saved.setAmount(amount != null ? amount : BigDecimal.ZERO);
                return saved;
            }
        };

        NotificationDAO stubNotifDao = new NotificationDAO() {
            @Override public Optional<Notification> findById(Long id) { return Optional.empty(); }
            @Override public List<Notification> findAll() { return notifStore; }
            @Override public Notification save(Notification entity) { notifStore.add(entity); return entity; }
            @Override public boolean update(Notification entity) { return true; }
            @Override public boolean deleteById(Long id) { return true; }
            @Override public List<Notification> findByUserId(Long userId) {
                return notifStore.stream().filter(n -> userId.equals(n.getUserId())).toList();
            }
            @Override public int countUnreadByUserId(Long userId) { return 0; }
            @Override public boolean markAllAsRead(Long userId) { return true; }
        };

        ActivityLogDAO stubLogDao = new ActivityLogDAO() {
            @Override public Optional<ActivityLog> findById(Long id) { return Optional.empty(); }
            @Override public List<ActivityLog> findAll() { return Collections.emptyList(); }
            @Override public ActivityLog save(ActivityLog entity) { return entity; }
            @Override public boolean update(ActivityLog entity) { return true; }
            @Override public boolean deleteById(Long id) { return true; }
            @Override public void log(Long userId, String action, String description) {}
            @Override public List<ActivityLog> findRecent(int limit) { return Collections.emptyList(); }
            @Override public List<ActivityLog> findPaginated(int offset, int limit) { return Collections.emptyList(); }
            @Override public int countTotalLogs() { return 0; }
        };

        eventService = new EventServiceImpl(stubEventDao, stubTicketDao, stubRegDao, stubLogDao);
        attendeeService = new AttendeeServiceImpl(stubEventDao, stubTicketDao, stubRegDao, stubNotifDao, stubLogDao);
    }

    @Test
    @DisplayName("Prior to approval, pending event is displayed as Under Review and cannot be registered")
    public void testPendingEventUnderReview() {
        AttendeeDashboardDTO dashboard = attendeeService.getAttendeeDashboard(attendeeId);

        AttendeeEventDTO hackathonDTO = dashboard.getUpcomingEvents().stream()
                .filter(e -> e.getEvent().getId().equals(2L))
                .findFirst()
                .orElse(null);

        assertNotNull(hackathonDTO, "Campus Hackathon should be present in catalog preview");
        assertTrue(hackathonDTO.isUnderReview(), "Pending event must have underReview = true");
        assertFalse(hackathonDTO.isOpenForRegistration(), "Pending event must NOT be open for registration");
        assertFalse(hackathonDTO.isRegistered(), "Attendee is not registered for Hackathon");

        // Attempting to register for a PENDING event must throw RegistrationException
        RegistrationException exception = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(2L, 2L, attendeeId)
        );
        assertTrue(exception.getMessage().toLowerCase().contains("not currently approved"),
                "Exception message must specify event is not approved");
    }

    @Test
    @DisplayName("Administrator approval updates persisted status and immediately synchronizes attendee dashboard to Open")
    public void testApprovalSynchronizesAttendeeDashboard() throws EventException, RegistrationException {
        // 1. Administrator approves event 2
        Long adminId = 1L;
        boolean approved = eventService.approveEvent(2L, adminId);
        assertTrue(approved, "Event approval must succeed");

        // Verify status in persistence store
        Event persistedEvent = eventService.getOrganizerEvent(2L, 2L);
        assertEquals(EventStatus.APPROVED, persistedEvent.getStatus(),
                "Persisted event status in database must be APPROVED");

        // 2. Attendee accesses dashboard immediately after approval
        AttendeeDashboardDTO dashboard = attendeeService.getAttendeeDashboard(attendeeId);

        AttendeeEventDTO hackathonDTO = dashboard.getUpcomingEvents().stream()
                .filter(e -> e.getEvent().getId().equals(2L))
                .findFirst()
                .orElse(null);

        assertNotNull(hackathonDTO);
        assertFalse(hackathonDTO.isUnderReview(), "Approved event is no longer under review");
        assertTrue(hackathonDTO.isOpenForRegistration(), "Approved event with available quota must be open for registration");
        assertEquals(100, hackathonDTO.getTotalAvailableTickets(), "Quota must be 100 available");

        // 3. Attendee can now successfully register
        Registration reg = attendeeService.registerForEvent(2L, 2L, attendeeId);
        assertNotNull(reg);
        assertEquals(RegistrationStatus.CONFIRMED, reg.getStatus());
        assertNotNull(reg.getEventTitle(), "Registered event title must not be null");
        assertEquals("Campus Hackathon & AI Sprint", reg.getEventTitle());
        assertEquals("General Pass", reg.getTicketType());
        assertNotNull(reg.getTransactionId(), "Transaction ID must be generated");

        // Verify that success message formatting uses the actual event title and never contains 'null'
        String successMessage = "Successfully registered for '" + reg.getEventTitle() + "'! Your ticket pass is confirmed.";
        assertEquals("Successfully registered for 'Campus Hackathon & AI Sprint'! Your ticket pass is confirmed.", successMessage);
        assertFalse(successMessage.contains("null"), "Success message must never contain 'null'");

        // 4. Dashboard now shows the event as Registered
        AttendeeDashboardDTO updatedDashboard = attendeeService.getAttendeeDashboard(attendeeId);
        AttendeeEventDTO registeredHackathon = updatedDashboard.getUpcomingEvents().stream()
                .filter(e -> e.getEvent().getId().equals(2L))
                .findFirst()
                .orElse(null);

        assertNotNull(registeredHackathon);
        assertTrue(registeredHackathon.isRegistered(), "Event must now show as Registered");
        assertFalse(registeredHackathon.isOpenForRegistration(), "Registered event cannot be registered again");
    }

    @Test
    @DisplayName("Prevent duplicate registration for already registered event")
    public void testDuplicateRegistrationPrevented() {
        // Attendee is already registered for Event 1 (Tech Symposium)
        assertTrue(attendeeService.isRegistered(1L, attendeeId));

        RegistrationException exception = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(1L, 1L, attendeeId)
        );
        assertTrue(exception.getMessage().toLowerCase().contains("already registered"),
                "Duplicate registration must throw RegistrationException");
    }

    @Test
    @DisplayName("Existing registration history is preserved and contains correct event and ticket details")
    public void testRegistrationHistoryPreserved() {
        AttendeeDashboardDTO dashboard = attendeeService.getAttendeeDashboard(attendeeId);
        List<Registration> history = dashboard.getRegistrations();

        assertNotNull(history);
        assertEquals(1, history.size(), "Attendee should have 1 confirmed registration");

        Registration reg = history.get(0);
        assertEquals("Annual University Tech Symposium 2026", reg.getEventTitle());
        assertEquals("VIP Pass", reg.getTicketType());
        assertEquals(RegistrationStatus.CONFIRMED, reg.getStatus());
    }

    @Test
    @DisplayName("Live database synchronization test against MySQL")
    public void testLiveDatabaseApprovalAndAttendeeSync() throws Exception {
        Assumptions.assumeTrue(dbAvailable, "Live MySQL required");

        EventDAO liveEventDao = new EventDAOImpl();
        TicketDAO liveTicketDao = new TicketDAOImpl();
        RegistrationDAO liveRegDao = new RegistrationDAOImpl();
        NotificationDAO liveNotifDao = new NotificationDAOImpl();
        ActivityLogDAO liveLogDao = new ActivityLogDAOImpl();

        AttendeeService liveAttendeeService = new AttendeeServiceImpl(
                liveEventDao, liveTicketDao, liveRegDao, liveNotifDao, liveLogDao
        );

        // Fetch Event 2 from live database
        Optional<Event> eventOpt = liveEventDao.findById(2L);
        assertTrue(eventOpt.isPresent(), "Event 2 must exist in database");
        Event event2 = eventOpt.get();

        // Check attendee dashboard view reflects real DB status
        AttendeeDashboardDTO dashboard = liveAttendeeService.getAttendeeDashboard(3L);
        AttendeeEventDTO dto = dashboard.getUpcomingEvents().stream()
                .filter(e -> e.getEvent().getId().equals(2L))
                .findFirst()
                .orElse(null);

        assertNotNull(dto, "Event 2 should be in attendee catalog");
        if (event2.getStatus() == EventStatus.APPROVED) {
            assertFalse(dto.isUnderReview(), "If approved in DB, underReview must be false");
        } else {
            assertTrue(dto.isUnderReview(), "If pending in DB, underReview must be true");
        }
    }
}
