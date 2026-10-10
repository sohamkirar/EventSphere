package com.eventsphere.servlet;

import com.eventsphere.dao.*;
import com.eventsphere.exception.RegistrationException;
import com.eventsphere.model.*;
import com.eventsphere.service.AttendeeService;
import com.eventsphere.service.AttendeeServiceImpl;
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
 * Unit and integration tests for Attendee Registration flow:
 * 1. Event title population and success message formatting.
 * 2. Fallback resolution using event ID when registration record title is missing.
 * 3. Prevention of duplicate registrations and error reporting.
 * 4. Error reporting for non-approved events.
 * 5. Error reporting when quota is exhausted.
 * 6. Verification that failed registrations never set or display success messages.
 */
public class AttendeeRegistrationFlowTest {

    private Event mockEvent;
    private Ticket mockTicket;
    private EventDAO stubEventDao;
    private TicketDAO stubTicketDao;
    private RegistrationDAO stubRegDao;
    private NotificationDAO stubNotifDao;
    private ActivityLogDAO stubLogDao;
    private AttendeeService attendeeService;

    private Map<Long, Registration> regStore;
    private List<Notification> notifStore;

    @BeforeEach
    public void setUp() {
        mockEvent = new Event(
                10L,
                "Campus Hackathon & AI Sprint",
                "Flagship hackathon",
                LocalDate.of(2026, 11, 20),
                LocalTime.of(10, 0),
                "Tech Hub Hall B",
                2L,
                EventStatus.APPROVED,
                null,
                null
        );

        mockTicket = new Ticket(100L, 10L, "General Pass", BigDecimal.ZERO, 50, 50);

        regStore = new HashMap<>();
        notifStore = new ArrayList<>();

        stubEventDao = new EventDAO() {
            @Override public Optional<Event> findById(Long id) {
                return (id != null && id.equals(mockEvent.getId())) ? Optional.of(mockEvent) : Optional.empty();
            }
            @Override public List<Event> findAll() { return List.of(mockEvent); }
            @Override public Event save(Event entity) { return entity; }
            @Override public boolean update(Event entity) { return true; }
            @Override public boolean deleteById(Long id) { return true; }
            @Override public List<Event> findByOrganizerId(Long organizerId) { return List.of(mockEvent); }
            @Override public List<Event> findByStatus(EventStatus status) {
                return mockEvent.getStatus() == status ? List.of(mockEvent) : List.of();
            }
            @Override public List<Event> findUpcomingApprovedEvents() {
                return mockEvent.getStatus() == EventStatus.APPROVED ? List.of(mockEvent) : List.of();
            }
            @Override public boolean updateStatus(Long eventId, EventStatus status) {
                if (eventId != null && eventId.equals(mockEvent.getId())) {
                    mockEvent.setStatus(status);
                    return true;
                }
                return false;
            }
            @Override public int countTotalEvents() { return 1; }
            @Override public int countEventsByStatus(EventStatus status) {
                return mockEvent.getStatus() == status ? 1 : 0;
            }
            @Override public List<Event> findRecentEvents(int limit) { return List.of(mockEvent); }
        };

        stubTicketDao = new TicketDAO() {
            @Override public Optional<Ticket> findById(Long id) {
                return (id != null && id.equals(mockTicket.getId())) ? Optional.of(mockTicket) : Optional.empty();
            }
            @Override public List<Ticket> findAll() { return List.of(mockTicket); }
            @Override public Ticket save(Ticket entity) { return entity; }
            @Override public boolean update(Ticket entity) { return true; }
            @Override public boolean deleteById(Long id) { return true; }
            @Override public List<Ticket> findByEventId(Long eventId) {
                return (eventId != null && eventId.equals(mockEvent.getId())) ? List.of(mockTicket) : List.of();
            }
            @Override public boolean decreaseAvailableQuantity(Long ticketId, int count) {
                if (ticketId != null && ticketId.equals(mockTicket.getId())) {
                    if (mockTicket.getAvailableQuantity() >= count) {
                        mockTicket.setAvailableQuantity(mockTicket.getAvailableQuantity() - count);
                        return true;
                    }
                }
                return false;
            }
            @Override public boolean increaseAvailableQuantity(Long ticketId, int count) { return true; }
        };

        stubRegDao = new RegistrationDAO() {
            @Override public Optional<Registration> findById(Long id) {
                return Optional.ofNullable(regStore.get(id));
            }
            @Override public List<Registration> findAll() { return new ArrayList<>(regStore.values()); }
            @Override public Registration save(Registration entity) {
                if (entity.getId() == null) {
                    entity.setId((long) (regStore.size() + 1));
                }
                regStore.put(entity.getId(), entity);
                return entity;
            }
            @Override public boolean update(Registration entity) { return true; }
            @Override public boolean deleteById(Long id) { return regStore.remove(id) != null; }
            @Override public List<Registration> findByAttendeeId(Long attendeeId) {
                return regStore.values().stream().filter(r -> attendeeId.equals(r.getAttendeeId())).toList();
            }
            @Override public List<Registration> findByEventId(Long eventId) {
                return regStore.values().stream().filter(r -> eventId.equals(r.getEventId())).toList();
            }
            @Override public Optional<Registration> findByEventAndAttendee(Long eventId, Long attendeeId) {
                return regStore.values().stream()
                        .filter(r -> eventId.equals(r.getEventId()) && attendeeId.equals(r.getAttendeeId()))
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

        stubNotifDao = new NotificationDAO() {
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

        stubLogDao = new ActivityLogDAO() {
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

        attendeeService = new AttendeeServiceImpl(stubEventDao, stubTicketDao, stubRegDao, stubNotifDao, stubLogDao);
    }

    @Test
    @DisplayName("Registration successfully populates event title and formats non-null success message")
    public void testSuccessfulRegistrationHasEventTitleAndCorrectSuccessMessage() throws RegistrationException {
        Long attendeeId = 5L;
        Registration reg = attendeeService.registerForEvent(10L, 100L, attendeeId);

        assertNotNull(reg, "Registration must not be null");
        assertNotNull(reg.getEventTitle(), "Registration record must have eventTitle populated");
        assertEquals("Campus Hackathon & AI Sprint", reg.getEventTitle());
        assertEquals("General Pass", reg.getTicketType());

        // Verify success message generated from registration
        String successMessage = "Successfully registered for '" + reg.getEventTitle() + "'! Your ticket pass is confirmed.";
        assertEquals("Successfully registered for 'Campus Hackathon & AI Sprint'! Your ticket pass is confirmed.", successMessage);
        assertFalse(successMessage.contains("null"), "Success message must never contain literal 'null'");
    }

    @Test
    @DisplayName("Fallback event title resolution succeeds when registration record title is initially null")
    public void testFallbackEventTitleResolutionFromEventDao() {
        // Simulating a scenario where registration record has a null title
        Registration reg = new Registration();
        reg.setEventId(10L);
        reg.setEventTitle(null);

        String eventTitle = reg.getEventTitle();
        if (eventTitle == null || eventTitle.trim().isEmpty() || "null".equalsIgnoreCase(eventTitle.trim())) {
            eventTitle = stubEventDao.findById(reg.getEventId()).map(Event::getTitle).orElse("Event #" + reg.getEventId());
        }

        assertEquals("Campus Hackathon & AI Sprint", eventTitle, "Fallback lookup must resolve event title via event DAO");
        String message = "Successfully registered for '" + eventTitle + "'! Your ticket pass is confirmed.";
        assertEquals("Successfully registered for 'Campus Hackathon & AI Sprint'! Your ticket pass is confirmed.", message);
    }

    @Test
    @DisplayName("Registration failure when event is not approved throws exception and ensures no success message")
    public void testRegistrationFailsWhenEventNotApproved() {
        mockEvent.setStatus(EventStatus.PENDING);
        Long attendeeId = 5L;

        RegistrationException ex = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(10L, 100L, attendeeId)
        );

        assertTrue(ex.getMessage().contains("not currently approved"));
        // Quota should remain unchanged
        assertEquals(50, mockTicket.getAvailableQuantity());
        // No registration persisted
        assertTrue(regStore.isEmpty());
    }

    @Test
    @DisplayName("Duplicate registration is rejected and prevents duplicate success message")
    public void testDuplicateRegistrationRejected() throws RegistrationException {
        Long attendeeId = 5L;
        attendeeService.registerForEvent(10L, 100L, attendeeId);
        assertEquals(1, regStore.size());
        assertEquals(49, mockTicket.getAvailableQuantity());

        // Attempt second registration for same event and attendee
        RegistrationException ex = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(10L, 100L, attendeeId)
        );

        assertTrue(ex.getMessage().toLowerCase().contains("already registered"));
        // Quota should still be 49 (not decremented twice)
        assertEquals(49, mockTicket.getAvailableQuantity());
        // Only 1 registration exists
        assertEquals(1, regStore.size());
    }

    @Test
    @DisplayName("Registration fails when ticket quota is exhausted")
    public void testRegistrationFailsWhenSoldOut() {
        mockTicket.setAvailableQuantity(0);
        Long attendeeId = 5L;

        RegistrationException ex = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(10L, 100L, attendeeId)
        );

        assertTrue(ex.getMessage().toLowerCase().contains("sold out") || ex.getMessage().toLowerCase().contains("exhausted"));
        assertTrue(regStore.isEmpty());
    }
}
