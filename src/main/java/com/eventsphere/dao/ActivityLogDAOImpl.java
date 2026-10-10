package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.model.ActivityLog;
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
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * JDBC implementation of {@link ActivityLogDAO}.
 */
public class ActivityLogDAOImpl implements ActivityLogDAO {

    private static final Logger LOGGER = Logger.getLogger(ActivityLogDAOImpl.class.getName());

    private static final String SELECT_BASE =
            "SELECT a.id, a.user_id, a.action, a.description, a.created_at, " +
            "       u.name AS user_name, u.email AS user_email " +
            "FROM activity_logs a " +
            "LEFT JOIN users u ON a.user_id = u.id ";

    @Override
    public void log(Long userId, String action, String description) {
        String sql = "INSERT INTO activity_logs (user_id, action, description) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            if (userId != null) {
                stmt.setLong(1, userId);
            } else {
                stmt.setNull(1, java.sql.Types.BIGINT);
            }
            stmt.setString(2, action != null ? action.trim() : "ACTION");
            stmt.setString(3, description != null ? description.trim() : "");
            stmt.executeUpdate();

        } catch (SQLException e) {
            // Log internally but do not abort main workflow on audit logging failure
            LOGGER.log(Level.WARNING, "Failed to persist activity log: " + action, e);
        }
    }

    @Override
    public List<ActivityLog> findRecent(int limit) {
        return findPaginated(0, limit);
    }

    @Override
    public List<ActivityLog> findPaginated(int offset, int limit) {
        String sql = SELECT_BASE + "ORDER BY a.created_at DESC LIMIT ? OFFSET ?";
        List<ActivityLog> logs = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, Math.max(1, limit));
            stmt.setInt(2, Math.max(0, offset));

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    logs.add(mapRowToLog(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving activity logs", e);
        }
        return logs;
    }

    @Override
    public int countTotalLogs() {
        String sql = "SELECT COUNT(*) FROM activity_logs";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error counting activity logs", e);
        }
        return 0;
    }

    @Override
    public Optional<ActivityLog> findById(Long id) {
        if (id == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE a.id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToLog(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error finding activity log: " + id, e);
        }
        return Optional.empty();
    }

    @Override
    public List<ActivityLog> findAll() {
        return findPaginated(0, 100);
    }

    @Override
    public ActivityLog save(ActivityLog entity) {
        if (entity == null) throw new IllegalArgumentException("ActivityLog cannot be null");
        log(entity.getUserId(), entity.getAction(), entity.getDescription());
        return entity;
    }

    @Override
    public boolean update(ActivityLog entity) {
        throw new UnsupportedOperationException("Audit logs are append-only and cannot be modified.");
    }

    @Override
    public boolean deleteById(Long id) {
        throw new UnsupportedOperationException("Audit logs are immutable and cannot be deleted individually.");
    }

    private ActivityLog mapRowToLog(ResultSet rs) throws SQLException {
        ActivityLog log = new ActivityLog();
        log.setId(rs.getLong("id"));

        long userId = rs.getLong("user_id");
        if (!rs.wasNull()) {
            log.setUserId(userId);
        }

        log.setAction(rs.getString("action"));
        log.setDescription(rs.getString("description"));
        log.setUserName(rs.getString("user_name"));
        log.setUserEmail(rs.getString("user_email"));

        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) {
            log.setCreatedAt(ts.toLocalDateTime());
        }
        return log;
    }
}
