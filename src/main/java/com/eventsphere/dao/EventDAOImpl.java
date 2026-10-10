package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;
import com.eventsphere.util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * JDBC implementation of {@link EventDAO}.
 */
public class EventDAOImpl implements EventDAO {

    private static final String SELECT_BASE =
            "SELECT e.id, e.title, e.description, e.date, e.time, e.venue, e.organizer_id, " +
            "       e.status, e.created_at, e.updated_at, u.name AS organizer_name, u.email AS organizer_email " +
            "FROM events e " +
            "LEFT JOIN users u ON e.organizer_id = u.id ";

    @Override
    public Optional<Event> findById(Long id) {
        if (id == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE e.id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToEvent(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving event with id: " + id, e);
        }
        return Optional.empty();
    }

    @Override
    public List<Event> findAll() {
        String sql = SELECT_BASE + "ORDER BY e.date ASC, e.time ASC";
        List<Event> events = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                events.add(mapRowToEvent(rs));
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving all events", e);
        }
        return events;
    }

    @Override
    public List<Event> findByStatus(EventStatus status) {
        if (status == null) return List.of();
        String sql = SELECT_BASE + "WHERE e.status = ? ORDER BY e.date ASC, e.time ASC";
        List<Event> events = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    events.add(mapRowToEvent(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving events with status: " + status, e);
        }
        return events;
    }

    @Override
    public List<Event> findByOrganizerId(Long organizerId) {
        if (organizerId == null) return List.of();
        String sql = SELECT_BASE + "WHERE e.organizer_id = ? ORDER BY e.date DESC";
        List<Event> events = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, organizerId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    events.add(mapRowToEvent(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving events for organizer: " + organizerId, e);
        }
        return events;
    }

    @Override
    public List<Event> findUpcomingApprovedEvents() {
        String sql = SELECT_BASE +
                "WHERE e.status = 'APPROVED' AND e.date >= CURRENT_DATE " +
                "ORDER BY e.date ASC, e.time ASC";
        List<Event> events = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                events.add(mapRowToEvent(rs));
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving upcoming approved events", e);
        }
        return events;
    }

    @Override
    public Event save(Event event) {
        if (event == null) {
            throw new IllegalArgumentException("Event entity cannot be null");
        }
        String sql = "INSERT INTO events (title, description, date, time, venue, organizer_id, status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setString(1, event.getTitle());
            stmt.setString(2, event.getDescription());
            stmt.setDate(3, event.getDate() != null ? Date.valueOf(event.getDate()) : null);
            stmt.setTime(4, event.getTime() != null ? Time.valueOf(event.getTime()) : null);
            stmt.setString(5, event.getVenue());
            stmt.setLong(6, event.getOrganizerId());
            stmt.setString(7, event.getStatus() != null ? event.getStatus().name() : EventStatus.PENDING.name());

            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) {
                throw new DatabaseException("Creating event failed, no rows affected.");
            }

            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    event.setId(generatedKeys.getLong(1));
                } else {
                    throw new DatabaseException("Creating event failed, no ID obtained.");
                }
            }
            return event;
        } catch (SQLException e) {
            throw new DatabaseException("Error persisting new event: " + event.getTitle(), e);
        }
    }

    @Override
    public boolean update(Event event) {
        if (event == null || event.getId() == null) {
            throw new IllegalArgumentException("Event or event ID cannot be null for update");
        }
        String sql = "UPDATE events SET title = ?, description = ?, date = ?, time = ?, venue = ?, status = ? " +
                     "WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, event.getTitle());
            stmt.setString(2, event.getDescription());
            stmt.setDate(3, event.getDate() != null ? Date.valueOf(event.getDate()) : null);
            stmt.setTime(4, event.getTime() != null ? Time.valueOf(event.getTime()) : null);
            stmt.setString(5, event.getVenue());
            stmt.setString(6, event.getStatus().name());
            stmt.setLong(7, event.getId());

            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error updating event: " + event.getId(), e);
        }
    }

    @Override
    public boolean updateStatus(Long eventId, EventStatus status) {
        if (eventId == null || status == null) return false;
        String sql = "UPDATE events SET status = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());
            stmt.setLong(2, eventId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error updating status for event: " + eventId, e);
        }
    }

    @Override
    public boolean deleteById(Long id) {
        if (id == null) return false;
        String sql = "DELETE FROM events WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error deleting event with id: " + id, e);
        }
    }

    @Override
    public int countTotalEvents() {
        String sql = "SELECT COUNT(*) FROM events";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error counting total events", e);
        }
        return 0;
    }

    @Override
    public int countEventsByStatus(EventStatus status) {
        if (status == null) return 0;
        String sql = "SELECT COUNT(*) FROM events WHERE status = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error counting events by status: " + status, e);
        }
        return 0;
    }

    @Override
    public List<Event> findRecentEvents(int limit) {
        String sql = SELECT_BASE + "ORDER BY e.created_at DESC LIMIT ?";
        List<Event> events = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, Math.max(1, limit));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    events.add(mapRowToEvent(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving recent events", e);
        }
        return events;
    }

    private Event mapRowToEvent(ResultSet rs) throws SQLException {
        Event event = new Event();
        event.setId(rs.getLong("id"));
        event.setTitle(rs.getString("title"));
        event.setDescription(rs.getString("description"));

        Date date = rs.getDate("date");
        if (date != null) {
            event.setDate(date.toLocalDate());
        }

        Time time = rs.getTime("time");
        if (time != null) {
            event.setTime(time.toLocalTime());
        }

        event.setVenue(rs.getString("venue"));
        event.setOrganizerId(rs.getLong("organizer_id"));
        event.setStatus(EventStatus.fromString(rs.getString("status")));
        event.setOrganizerName(rs.getString("organizer_name"));
        event.setOrganizerEmail(rs.getString("organizer_email"));

        Timestamp createdTs = rs.getTimestamp("created_at");
        if (createdTs != null) {
            event.setCreatedAt(createdTs.toLocalDateTime());
        }

        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            event.setUpdatedAt(updatedTs.toLocalDateTime());
        }

        return event;
    }
}
