package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.model.Ticket;
import com.eventsphere.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * JDBC implementation of {@link TicketDAO}.
 */
public class TicketDAOImpl implements TicketDAO {

    private static final String SELECT_BASE =
            "SELECT id, event_id, ticket_type, price, quantity, available_quantity, created_at, updated_at FROM tickets ";

    @Override
    public Optional<Ticket> findById(Long id) {
        if (id == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToTicket(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving ticket with id: " + id, e);
        }
        return Optional.empty();
    }

    @Override
    public List<Ticket> findAll() {
        String sql = SELECT_BASE + "ORDER BY id ASC";
        List<Ticket> tickets = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                tickets.add(mapRowToTicket(rs));
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving all tickets", e);
        }
        return tickets;
    }

    @Override
    public List<Ticket> findByEventId(Long eventId) {
        if (eventId == null) return List.of();
        String sql = SELECT_BASE + "WHERE event_id = ? ORDER BY price ASC";
        List<Ticket> tickets = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, eventId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    tickets.add(mapRowToTicket(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving tickets for event: " + eventId, e);
        }
        return tickets;
    }

    @Override
    public Ticket save(Ticket ticket) {
        if (ticket == null) {
            throw new IllegalArgumentException("Ticket entity cannot be null");
        }
        String sql = "INSERT INTO tickets (event_id, ticket_type, price, quantity, available_quantity) " +
                     "VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setLong(1, ticket.getEventId());
            stmt.setString(2, ticket.getTicketType());
            stmt.setBigDecimal(3, ticket.getPrice());
            stmt.setInt(4, ticket.getQuantity());
            stmt.setInt(5, ticket.getAvailableQuantity() != null ? ticket.getAvailableQuantity() : ticket.getQuantity());

            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) {
                throw new DatabaseException("Creating ticket failed, no rows affected.");
            }

            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    ticket.setId(generatedKeys.getLong(1));
                } else {
                    throw new DatabaseException("Creating ticket failed, no ID obtained.");
                }
            }
            return ticket;
        } catch (SQLException e) {
            throw new DatabaseException("Error persisting new ticket for event: " + ticket.getEventId(), e);
        }
    }

    @Override
    public boolean update(Ticket ticket) {
        if (ticket == null || ticket.getId() == null) {
            throw new IllegalArgumentException("Ticket or ticket ID cannot be null for update");
        }
        String sql = "UPDATE tickets SET ticket_type = ?, price = ?, quantity = ?, available_quantity = ? " +
                     "WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, ticket.getTicketType());
            stmt.setBigDecimal(2, ticket.getPrice());
            stmt.setInt(3, ticket.getQuantity());
            stmt.setInt(4, ticket.getAvailableQuantity());
            stmt.setLong(5, ticket.getId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error updating ticket: " + ticket.getId(), e);
        }
    }

    @Override
    public boolean decreaseAvailableQuantity(Long ticketId, int count) {
        if (ticketId == null || count <= 0) return false;
        // Atomic condition guarantees no overselling race condition in concurrent ticket purchase
        String sql = "UPDATE tickets SET available_quantity = available_quantity - ? " +
                     "WHERE id = ? AND available_quantity >= ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, count);
            stmt.setLong(2, ticketId);
            stmt.setInt(3, count);

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error decreasing ticket quantity for ticket: " + ticketId, e);
        }
    }

    @Override
    public boolean increaseAvailableQuantity(Long ticketId, int count) {
        if (ticketId == null || count <= 0) return false;
        String sql = "UPDATE tickets SET available_quantity = LEAST(quantity, available_quantity + ?) " +
                     "WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, count);
            stmt.setLong(2, ticketId);

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error restoring ticket quantity for ticket: " + ticketId, e);
        }
    }

    @Override
    public boolean deleteById(Long id) {
        if (id == null) return false;
        String sql = "DELETE FROM tickets WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error deleting ticket with id: " + id, e);
        }
    }

    private Ticket mapRowToTicket(ResultSet rs) throws SQLException {
        Ticket ticket = new Ticket();
        ticket.setId(rs.getLong("id"));
        ticket.setEventId(rs.getLong("event_id"));
        ticket.setTicketType(rs.getString("ticket_type"));
        ticket.setPrice(rs.getBigDecimal("price"));
        ticket.setQuantity(rs.getInt("quantity"));
        ticket.setAvailableQuantity(rs.getInt("available_quantity"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            ticket.setCreatedAt(createdTs.toLocalDateTime());
        }

        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            ticket.setUpdatedAt(updatedTs.toLocalDateTime());
        }

        return ticket;
    }
}
