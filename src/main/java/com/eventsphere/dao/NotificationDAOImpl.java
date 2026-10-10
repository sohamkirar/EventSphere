package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.model.Notification;
import com.eventsphere.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * JDBC implementation of {@link NotificationDAO}.
 */
public class NotificationDAOImpl implements NotificationDAO {

    private static final String SELECT_BASE =
            "SELECT id, user_id, event_id, message, is_read, created_at " +
            "FROM notifications ";

    @Override
    public Optional<Notification> findById(Long id) {
        if (id == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToNotification(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving notification with id: " + id, e);
        }
        return Optional.empty();
    }

    @Override
    public List<Notification> findAll() {
        String sql = SELECT_BASE + "ORDER BY created_at DESC";
        List<Notification> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                list.add(mapRowToNotification(rs));
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving all notifications", e);
        }
        return list;
    }

    @Override
    public List<Notification> findByUserId(Long userId) {
        if (userId == null) return List.of();
        String sql = SELECT_BASE + "WHERE user_id = ? ORDER BY created_at DESC";
        List<Notification> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRowToNotification(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving notifications for user: " + userId, e);
        }
        return list;
    }

    @Override
    public int countUnreadByUserId(Long userId) {
        if (userId == null) return 0;
        String sql = "SELECT COUNT(*) FROM notifications WHERE user_id = ? AND is_read = FALSE";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error counting unread notifications for user: " + userId, e);
        }
        return 0;
    }

    @Override
    public boolean markAllAsRead(Long userId) {
        if (userId == null) return false;
        String sql = "UPDATE notifications SET is_read = TRUE WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, userId);
            return stmt.executeUpdate() >= 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error marking notifications as read for user: " + userId, e);
        }
    }

    @Override
    public Notification save(Notification notification) {
        if (notification == null) {
            throw new IllegalArgumentException("Notification entity cannot be null");
        }
        String sql = "INSERT INTO notifications (user_id, event_id, message, is_read) VALUES (?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setLong(1, notification.getUserId());
            if (notification.getEventId() != null) {
                stmt.setLong(2, notification.getEventId());
            } else {
                stmt.setNull(2, Types.BIGINT);
            }
            stmt.setString(3, notification.getMessage());
            stmt.setBoolean(4, notification.isRead());

            int affected = stmt.executeUpdate();
            if (affected == 0) {
                throw new DatabaseException("Creating notification failed, no rows affected.");
            }

            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    notification.setId(generatedKeys.getLong(1));
                }
            }
            return notification;
        } catch (SQLException e) {
            throw new DatabaseException("Error saving notification", e);
        }
    }

    @Override
    public boolean update(Notification notification) {
        if (notification == null || notification.getId() == null) return false;
        String sql = "UPDATE notifications SET is_read = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setBoolean(1, notification.isRead());
            stmt.setLong(2, notification.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error updating notification: " + notification.getId(), e);
        }
    }

    @Override
    public boolean deleteById(Long id) {
        if (id == null) return false;
        String sql = "DELETE FROM notifications WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error deleting notification with id: " + id, e);
        }
    }

    private Notification mapRowToNotification(ResultSet rs) throws SQLException {
        Notification n = new Notification();
        n.setId(rs.getLong("id"));
        n.setUserId(rs.getLong("user_id"));
        long eventId = rs.getLong("event_id");
        if (!rs.wasNull()) {
            n.setEventId(eventId);
        }
        n.setMessage(rs.getString("message"));
        n.setRead(rs.getBoolean("is_read"));

        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) {
            n.setCreatedAt(ts.toLocalDateTime());
        }
        return n;
    }
}
