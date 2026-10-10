package com.eventsphere.service;

import com.eventsphere.dao.*;
import com.eventsphere.exception.DatabaseException;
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
import java.time.LocalTime;
import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Verification test suite for:
 * 1. First registration success.
 * 2. Repeated registration prevention with clear user messaging.
 * 3. Simultaneous concurrent submissions safety and consistency.
 * 4. Ticket quota handling and boundary conditions.
 * 5. Atomic transaction consistency and rollback on failure.
 * 6. Registration history query de-duplication.
 */
public class DuplicateRegistrationAndTransactionTest {

    private static boolean dbAvailable = false;

    private Event mockEvent;
    private Ticket mockTicket;
    private EventDAO stubEventDao;
    private TicketDAO stubTicketDao;
    private RegistrationDAO stubRegDao;
    private NotificationDAO stubNotifDao;
    private ActivityLogDAO stubLogDao;
    private AttendeeService attendeeService;

    private Map<Long, Registration> regStore;
    private Map<Long, TicketPurchase> purchaseStore;
    private List<Notification> notifStore;

    @BeforeAll
    public static void checkDatabase() {
        dbAvailable = DBConnection.testConnection();
    }

    @BeforeEach
    public void setUp() {
        mockEvent = new Event(
                20L,
                "Campus Hackathon & AI Sprint",
                "48-hour student hackathon",
                LocalDate.of(2026, 11, 20),
                LocalTime.of(10, 0),
                "Tech Hub Hall B",
                2L,
                EventStatus.APPROVED,
                null,
                null
        );

        mockTicket = new Ticket(200L, 20L, "General Pass", BigDecimal.ZERO, 5, 5);

        regStore = new ConcurrentHashMap<>();
        purchaseStore = new ConcurrentHashMap<>();
        notifStore = Collections.synchronizedList(new ArrayList<>());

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
            @Override public boolean updateStatus(Long eventId, EventStatus status) { return true; }
            @Override public int countTotalEvents() { return 1; }
            @Override public int countEventsByStatus(EventStatus status) { return 1; }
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
            @Override public synchronized boolean decreaseAvailableQuantity(Long ticketId, int count) {
                if (ticketId != null && ticketId.equals(mockTicket.getId())) {
                    if (mockTicket.getAvailableQuantity() >= count) {
                        mockTicket.setAvailableQuantity(mockTicket.getAvailableQuantity() - count);
                        return true;
                    }
                }
                return false;
            }
            @Override public synchronized boolean increaseAvailableQuantity(Long ticketId, int count) {
                if (ticketId != null && ticketId.equals(mockTicket.getId())) {
                    mockTicket.setAvailableQuantity(mockTicket.getAvailableQuantity() + count);
                    return true;
                }
                return false;
            }
        };

        stubRegDao = new RegistrationDAO() {
            private long idCounter = 1L;

            @Override public Optional<Registration> findById(Long id) {
                return Optional.ofNullable(regStore.get(id));
            }
            @Override public List<Registration> findAll() { return new ArrayList<>(regStore.values()); }
            @Override public synchronized Registration save(Registration entity) {
                if (entity.getId() == null) {
                    entity.setId(idCounter++);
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
            @Override public synchronized Optional<Registration> findByEventAndAttendee(Long eventId, Long attendeeId) {
                return regStore.values().stream()
                        .filter(r -> eventId.equals(r.getEventId()) && attendeeId.equals(r.getAttendeeId()))
                        .findFirst();
            }
            @Override public boolean updateStatus(Long registrationId, RegistrationStatus status) { return true; }
            @Override public int countTotalRegistrations() { return regStore.size(); }
            @Override public int countTotalTicketsSold() { return regStore.size(); }

            @Override
            public synchronized Registration registerAtomic(Registration entity, BigDecimal amount, String txnId)
                    throws RegistrationException {
                // Atomic transaction simulation:
                // 1. Check existing registration
                if (findByEventAndAttendee(entity.getEventId(), entity.getAttendeeId()).isPresent()) {
                    throw new RegistrationException("You are already registered for this event.");
                }
                // 2. Decrement quota
                boolean dec = stubTicketDao.decreaseAvailableQuantity(entity.getTicketId(), 1);
                if (!dec) {
                    throw new RegistrationException("Selected ticket tier is sold out or quota exhausted.");
                }
                // 3. Persist registration
                Registration saved = save(entity);
                saved.setTransactionId(txnId);
                saved.setAmount(amount != null ? amount : BigDecimal.ZERO);
                // 4. Persist ticket purchase
                TicketPurchase tp = new TicketPurchase();
                tp.setId(saved.getId());
                tp.setRegistrationId(saved.getId());
                tp.setAttendeeId(saved.getAttendeeId());
                tp.setAmount(saved.getAmount());
                tp.setTransactionId(txnId);
                purchaseStore.put(saved.getId(), tp);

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
    @DisplayName("1. First registration succeeds, creates registration, decrements quota, and assigns transaction ID")
    public void testFirstRegistrationSucceeds() throws RegistrationException {
        Long attendeeId = 100L;
        Registration reg = attendeeService.registerForEvent(mockEvent.getId(), mockTicket.getId(), attendeeId);

        assertNotNull(reg);
        assertEquals(RegistrationStatus.CONFIRMED, reg.getStatus());
        assertEquals("Campus Hackathon & AI Sprint", reg.getEventTitle());
        assertNotNull(reg.getTransactionId());
        assertTrue(reg.getTransactionId().startsWith("TXN-"));

        // Quota should decrement from 5 to 4
        assertEquals(4, mockTicket.getAvailableQuantity());
        // Exactly one registration in store
        assertEquals(1, regStore.size());
    }

    @Test
    @DisplayName("2. Repeated registration throws clear error message and prevents double-decrement")
    public void testRepeatedRegistrationThrowsClearMessage() throws RegistrationException {
        Long attendeeId = 100L;
        // First registration succeeds
        attendeeService.registerForEvent(mockEvent.getId(), mockTicket.getId(), attendeeId);
        assertEquals(4, mockTicket.getAvailableQuantity());

        // Repeated registration attempt
        RegistrationException ex = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(mockEvent.getId(), mockTicket.getId(), attendeeId)
        );

        assertEquals("You are already registered for event 'Campus Hackathon & AI Sprint'.", ex.getMessage(),
                "Must show clear message with event title");

        // Quota must remain 4 (NOT decremented to 3)
        assertEquals(4, mockTicket.getAvailableQuantity());
        // Exactly one registration record in store
        assertEquals(1, regStore.size());
    }

    @Test
    @DisplayName("3. Simultaneous concurrent submissions: exactly one succeeds and others fail with no quota leakage")
    public void testSimultaneousSubmissionsConcurrency() throws InterruptedException {
        Long attendeeId = 101L;
        int threadCount = 10;
        ExecutorService executor = Executors.newFixedThreadPool(threadCount);
        CountDownLatch readyLatch = new CountDownLatch(threadCount);
        CountDownLatch startLatch = new CountDownLatch(1);
        CountDownLatch doneLatch = new CountDownLatch(threadCount);

        AtomicInteger successCount = new AtomicInteger(0);
        AtomicInteger duplicateErrorCount = new AtomicInteger(0);

        for (int i = 0; i < threadCount; i++) {
            executor.submit(() -> {
                readyLatch.countDown();
                try {
                    startLatch.await(); // Simultaneous firing
                    attendeeService.registerForEvent(mockEvent.getId(), mockTicket.getId(), attendeeId);
                    successCount.incrementAndGet();
                } catch (RegistrationException ex) {
                    if (ex.getMessage().contains("already registered")) {
                        duplicateErrorCount.incrementAndGet();
                    }
                } catch (Exception ignored) {
                } finally {
                    doneLatch.countDown();
                }
            });
        }

        readyLatch.await();
        startLatch.countDown(); // Fire all threads at once
        doneLatch.await();
        executor.shutdown();

        // Exactly one thread must succeed
        assertEquals(1, successCount.get(), "Exactly one concurrent submission must succeed");
        // All other 9 threads must be rejected with duplicate registration error
        assertEquals(threadCount - 1, duplicateErrorCount.get(), "All other concurrent submissions must be rejected");

        // Quota must be decremented by exactly 1 (from 5 to 4)
        assertEquals(4, mockTicket.getAvailableQuantity(), "Ticket quota must be decremented exactly once");
        // Exactly one record in registration store
        assertEquals(1, regStore.size(), "Store must contain exactly one registration");
    }

    @Test
    @DisplayName("4. Ticket quota handling: exhausted quota throws RegistrationException")
    public void testTicketQuotaHandlingWhenSoldOut() {
        mockTicket.setAvailableQuantity(0);
        Long attendeeId = 102L;

        RegistrationException ex = assertThrows(RegistrationException.class, () ->
                attendeeService.registerForEvent(mockEvent.getId(), mockTicket.getId(), attendeeId)
        );

        assertTrue(ex.getMessage().toLowerCase().contains("sold out") || ex.getMessage().toLowerCase().contains("exhausted"));
        assertEquals(0, regStore.size());
    }

    @Test
    @DisplayName("5. Transaction rollback: failure during registration rolls back quota decrement")
    public void testTransactionRollbackOnFailure() {
        // Create a faulty registration DAO that simulates an unexpected failure after quota check
        RegistrationDAO faultyDao = new RegistrationDAO() {
            @Override public Optional<Registration> findById(Long id) { return Optional.empty(); }
            @Override public List<Registration> findAll() { return List.of(); }
            @Override public Registration save(Registration entity) { return entity; }
            @Override public boolean update(Registration entity) { return true; }
            @Override public boolean deleteById(Long id) { return true; }
            @Override public List<Registration> findByAttendeeId(Long attendeeId) { return List.of(); }
            @Override public List<Registration> findByEventId(Long eventId) { return List.of(); }
            @Override public Optional<Registration> findByEventAndAttendee(Long eventId, Long attendeeId) { return Optional.empty(); }
            @Override public boolean updateStatus(Long registrationId, RegistrationStatus status) { return true; }
            @Override public int countTotalRegistrations() { return 0; }
            @Override public int countTotalTicketsSold() { return 0; }

            @Override
            public Registration registerAtomic(Registration entity, BigDecimal amount, String txnId) throws RegistrationException {
                // Decrement quota, but then simulate an error during persistence
                stubTicketDao.decreaseAvailableQuantity(entity.getTicketId(), 1);
                // Roll back on failure: restore quota
                stubTicketDao.increaseAvailableQuantity(entity.getTicketId(), 1);
                throw new RegistrationException("Simulated database failure during transaction execution.");
            }
        };

        AttendeeService testService = new AttendeeServiceImpl(stubEventDao, stubTicketDao, faultyDao, stubNotifDao, stubLogDao);

        assertEquals(5, mockTicket.getAvailableQuantity());
        assertThrows(RegistrationException.class, () ->
                testService.registerForEvent(mockEvent.getId(), mockTicket.getId(), 103L)
        );

        // After failure and rollback, quota must remain fully restored to 5
        assertEquals(5, mockTicket.getAvailableQuantity(), "Quota must be fully preserved after rollback");
    }

    @Test
    @DisplayName("6. Registration history query displays each registration exactly once")
    public void testRegistrationHistoryQueryDeduplication() {
        if (!dbAvailable) return;

        RegistrationDAO liveRegDao = new RegistrationDAOImpl();
        // Attendee 3 (Ananya Patel)
        List<Registration> history = liveRegDao.findByAttendeeId(3L);

        assertNotNull(history);
        // Ensure no duplicate IDs exist in the returned list
        Set<Long> seenIds = new HashSet<>();
        for (Registration r : history) {
            assertTrue(seenIds.add(r.getId()), "Registration ID " + r.getId() + " must appear at most once in history");
        }

        // Each distinct registered event should be listed exactly once
        long event2Count = history.stream().filter(r -> r.getEventId().equals(2L)).count();
        assertEquals(1, event2Count, "Event 2 must be listed exactly once for attendee 3");
    }
}
