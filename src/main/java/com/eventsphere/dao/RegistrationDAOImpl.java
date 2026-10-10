package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.exception.RegistrationException;
import com.eventsphere.model.Registration;
import com.eventsphere.model.RegistrationStatus;
import com.eventsphere.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

/**
 * JDBC implementation of {@link RegistrationDAO}.
 */
public class RegistrationDAOImpl implements RegistrationDAO {

    private static final String SELECT_BASE =
            "SELECT r.id, r.event_id, r.attendee_id, r.ticket_id, r.registration_date, r.status, " +
            "       r.updated_at, " +
            "       e.title AS event_title, " +
            "       u.name AS attendee_name, u.email AS attendee_email, " +
            "       t.ticket_type AS ticket_type, t.price AS ticket_price, " +
            "       tp.amount AS purchase_amount, tp.transaction_id AS transaction_id " +
            "FROM registrations r " +
            "JOIN events e ON r.event_id = e.id " +
            "JOIN users u ON r.attendee_id = u.id " +
            "JOIN tickets t ON r.ticket_id = t.id " +
            "LEFT JOIN (" +
            "    SELECT tp1.registration_id, tp1.amount, tp1.transaction_id " +
            "    FROM ticket_purchases tp1 " +
            "    INNER JOIN (" +
            "        SELECT registration_id, MIN(id) AS min_id " +
            "        FROM ticket_purchases " +
            "        GROUP BY registration_id " +
            "    ) tp2 ON tp1.id = tp2.min_id " +
            ") tp ON r.id = tp.registration_id ";

    @Override
    public Optional<Registration> findById(Long id) {
        if (id == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE r.id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToRegistration(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving registration with id: " + id, e);
        }
        return Optional.empty();
    }

    @Override
    public List<Registration> findAll() {
        String sql = SELECT_BASE + "ORDER BY r.registration_date DESC";
        Map<Long, Registration> uniqueMap = new LinkedHashMap<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Registration reg = mapRowToRegistration(rs);
                uniqueMap.putIfAbsent(reg.getId(), reg);
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving all registrations", e);
        }
        return new ArrayList<>(uniqueMap.values());
    }

    @Override
    public List<Registration> findByAttendeeId(Long attendeeId) {
        if (attendeeId == null) return List.of();
        String sql = SELECT_BASE + "WHERE r.attendee_id = ? ORDER BY r.registration_date DESC";
        Map<Long, Registration> uniqueMap = new LinkedHashMap<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, attendeeId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Registration reg = mapRowToRegistration(rs);
                    uniqueMap.putIfAbsent(reg.getId(), reg);
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving registrations for attendee: " + attendeeId, e);
        }
        return new ArrayList<>(uniqueMap.values());
    }

    @Override
    public List<Registration> findByEventId(Long eventId) {
        if (eventId == null) return List.of();
        String sql = SELECT_BASE + "WHERE r.event_id = ? ORDER BY r.registration_date DESC";
        Map<Long, Registration> uniqueMap = new LinkedHashMap<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, eventId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Registration reg = mapRowToRegistration(rs);
                    uniqueMap.putIfAbsent(reg.getId(), reg);
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving registrations for event: " + eventId, e);
        }
        return new ArrayList<>(uniqueMap.values());
    }

    @Override
    public Optional<Registration> findByEventAndAttendee(Long eventId, Long attendeeId) {
        if (eventId == null || attendeeId == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE r.event_id = ? AND r.attendee_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, eventId);
            stmt.setLong(2, attendeeId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToRegistration(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error finding registration for event: " + eventId + " and attendee: " + attendeeId, e);
        }
        return Optional.empty();
    }

    @Override
    public Registration save(Registration registration) {
        if (registration == null) {
            throw new IllegalArgumentException("Registration entity cannot be null");
        }
        String sql = "INSERT INTO registrations (event_id, attendee_id, ticket_id, status) VALUES (?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setLong(1, registration.getEventId());
            stmt.setLong(2, registration.getAttendeeId());
            stmt.setLong(3, registration.getTicketId());
            stmt.setString(4, registration.getStatus() != null ? registration.getStatus().name() : RegistrationStatus.CONFIRMED.name());

            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) {
                throw new DatabaseException("Creating registration failed, no rows affected.");
            }

            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    registration.setId(generatedKeys.getLong(1));
                } else {
                    throw new DatabaseException("Creating registration failed, no ID obtained.");
                }
            }
            return registration;
        } catch (SQLException e) {
            throw new DatabaseException("Error persisting registration for event: " + registration.getEventId(), e);
        }
    }

    @Override
    public boolean update(Registration registration) {
        if (registration == null || registration.getId() == null) {
            throw new IllegalArgumentException("Registration or registration ID cannot be null for update");
        }
        String sql = "UPDATE registrations SET status = ?, ticket_id = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, registration.getStatus().name());
            stmt.setLong(2, registration.getTicketId());
            stmt.setLong(3, registration.getId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error updating registration: " + registration.getId(), e);
        }
    }

    @Override
    public boolean updateStatus(Long registrationId, RegistrationStatus status) {
        if (registrationId == null || status == null) return false;
        String sql = "UPDATE registrations SET status = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());
            stmt.setLong(2, registrationId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error updating status for registration: " + registrationId, e);
        }
    }

    @Override
    public boolean deleteById(Long id) {
        if (id == null) return false;
        String sql = "DELETE FROM registrations WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error deleting registration with id: " + id, e);
        }
    }

    @Override
    public int countTotalRegistrations() {
        String sql = "SELECT COUNT(*) FROM registrations";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error counting registrations", e);
        }
        return 0;
    }

    @Override
    public int countTotalTicketsSold() {
        String sql = "SELECT COALESCE(SUM(quantity - available_quantity), 0) FROM tickets";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error counting tickets sold", e);
        }
        return 0;
    }

    @Override
    public Registration registerAtomic(Registration registration, BigDecimal amount, String txnId)
            throws RegistrationException {
        if (registration == null) {
            throw new IllegalArgumentException("Registration entity cannot be null");
        }
        if (registration.getEventId() == null || registration.getAttendeeId() == null || registration.getTicketId() == null) {
            throw new RegistrationException("Event ID, Attendee ID, and Ticket ID are required for registration.");
        }

        String checkExistingSql = "SELECT id, status FROM registrations WHERE event_id = ? AND attendee_id = ? FOR UPDATE";
        String decrementTicketSql = "UPDATE tickets SET available_quantity = available_quantity - 1 WHERE id = ? AND available_quantity > 0";
        String insertRegSql = "INSERT INTO registrations (event_id, attendee_id, ticket_id, status) VALUES (?, ?, ?, ?)";
        String insertPurchaseSql = "INSERT INTO ticket_purchases (registration_id, attendee_id, amount, payment_status, payment_method, transaction_id) " +
                                   "VALUES (?, ?, ?, 'COMPLETED', 'CREDIT_CARD', ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Pessimistic lock & check for existing registration
                try (PreparedStatement checkStmt = conn.prepareStatement(checkExistingSql)) {
                    checkStmt.setLong(1, registration.getEventId());
                    checkStmt.setLong(2, registration.getAttendeeId());
                    try (ResultSet rs = checkStmt.executeQuery()) {
                        if (rs.next()) {
                            String statusStr = rs.getString("status");
                            if ("CONFIRMED".equalsIgnoreCase(statusStr)) {
                                conn.rollback();
                                throw new RegistrationException("You are already registered for this event.");
                            }
                        }
                    }
                }

                // 2. Atomically decrement ticket quota within transaction
                try (PreparedStatement ticketStmt = conn.prepareStatement(decrementTicketSql)) {
                    ticketStmt.setLong(1, registration.getTicketId());
                    int updated = ticketStmt.executeUpdate();
                    if (updated == 0) {
                        conn.rollback();
                        throw new RegistrationException("Selected ticket tier is sold out or quota exhausted.");
                    }
                }

                // 3. Persist registration record within transaction
                try (PreparedStatement regStmt = conn.prepareStatement(insertRegSql, Statement.RETURN_GENERATED_KEYS)) {
                    regStmt.setLong(1, registration.getEventId());
                    regStmt.setLong(2, registration.getAttendeeId());
                    regStmt.setLong(3, registration.getTicketId());
                    regStmt.setString(4, registration.getStatus() != null ? registration.getStatus().name() : RegistrationStatus.CONFIRMED.name());

                    int regUpdated = regStmt.executeUpdate();
                    if (regUpdated == 0) {
                        conn.rollback();
                        throw new DatabaseException("Creating registration failed, no rows affected.");
                    }

                    try (ResultSet keys = regStmt.getGeneratedKeys()) {
                        if (keys.next()) {
                            registration.setId(keys.getLong(1));
                        } else {
                            conn.rollback();
                            throw new DatabaseException("Creating registration failed, no generated ID obtained.");
                        }
                    }
                }

                // 4. Persist ticket purchase audit within transaction
                try (PreparedStatement purchaseStmt = conn.prepareStatement(insertPurchaseSql)) {
                    purchaseStmt.setLong(1, registration.getId());
                    purchaseStmt.setLong(2, registration.getAttendeeId());
                    purchaseStmt.setBigDecimal(3, amount != null ? amount : BigDecimal.ZERO);
                    purchaseStmt.setString(4, txnId);
                    purchaseStmt.executeUpdate();
                }

                conn.commit();
                registration.setTransactionId(txnId);
                registration.setAmount(amount != null ? amount : BigDecimal.ZERO);
                return registration;

            } catch (SQLIntegrityConstraintViolationException e) {
                conn.rollback();
                throw new RegistrationException("You are already registered for this event.");
            } catch (SQLException e) {
                conn.rollback();
                if (e.getErrorCode() == 1062) { // MySQL Duplicate Entry
                    throw new RegistrationException("You are already registered for this event.");
                }
                throw new DatabaseException("Error processing registration transaction: " + e.getMessage(), e);
            } catch (Exception e) {
                conn.rollback();
                if (e instanceof RegistrationException) {
                    throw (RegistrationException) e;
                }
                throw new DatabaseException("Unexpected error during registration transaction: " + e.getMessage(), e);
            } finally {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException ignored) {}
            }
        } catch (SQLException e) {
            throw new DatabaseException("Failed to acquire database connection for registration: " + e.getMessage(), e);
        }
    }

    private Registration mapRowToRegistration(ResultSet rs) throws SQLException {
        Registration reg = new Registration();
        reg.setId(rs.getLong("id"));
        reg.setEventId(rs.getLong("event_id"));
        reg.setAttendeeId(rs.getLong("attendee_id"));
        reg.setTicketId(rs.getLong("ticket_id"));

        Timestamp regTs = rs.getTimestamp("registration_date");
        if (regTs != null) {
            reg.setRegistrationDate(regTs.toLocalDateTime());
            reg.setCreatedAt(regTs.toLocalDateTime());
        }

        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            reg.setUpdatedAt(updatedTs.toLocalDateTime());
        }

        reg.setStatus(RegistrationStatus.fromString(rs.getString("status")));
        reg.setEventTitle(rs.getString("event_title"));
        reg.setAttendeeName(rs.getString("attendee_name"));
        reg.setAttendeeEmail(rs.getString("attendee_email"));
        reg.setTicketType(rs.getString("ticket_type"));

        java.math.BigDecimal amt = rs.getBigDecimal("purchase_amount");
        if (amt == null) {
            amt = rs.getBigDecimal("ticket_price");
        }
        reg.setAmount(amt != null ? amt : java.math.BigDecimal.ZERO);

        String txn = rs.getString("transaction_id");
        reg.setTransactionId(txn != null ? txn : "TXN-" + reg.getId());

        return reg;
    }
}
