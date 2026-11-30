package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.model.SystemSetting;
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
 * JDBC implementation of {@link SystemSettingDAO}.
 */
public class SystemSettingDAOImpl implements SystemSettingDAO {

    private static final String SELECT_BASE =
            "SELECT id, setting_key, setting_value, description, updated_at FROM system_settings ";

    @Override
    public Optional<SystemSetting> findById(Long id) {
        if (id == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToSetting(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving setting with id: " + id, e);
        }
        return Optional.empty();
    }

    @Override
    public Optional<SystemSetting> findByKey(String settingKey) {
        if (settingKey == null) return Optional.empty();
        String sql = SELECT_BASE + "WHERE setting_key = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, settingKey.trim());
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRowToSetting(rs));
                }
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving setting by key: " + settingKey, e);
        }
        return Optional.empty();
    }

    @Override
    public List<SystemSetting> findAll() {
        String sql = SELECT_BASE + "ORDER BY setting_key ASC";
        List<SystemSetting> settings = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                settings.add(mapRowToSetting(rs));
            }
        } catch (SQLException e) {
            throw new DatabaseException("Error retrieving all system settings", e);
        }
        return settings;
    }

    @Override
    public boolean updateValue(String settingKey, String settingValue) {
        if (settingKey == null) return false;
        String sql = "UPDATE system_settings SET setting_value = ? WHERE setting_key = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, settingValue != null ? settingValue.trim() : "");
            stmt.setString(2, settingKey.trim());
            int affected = stmt.executeUpdate();
            if (affected > 0) {
                return true;
            }
            // When updated with unchanged value, MySQL returns 0 affected rows; verify setting exists
            return findByKey(settingKey).isPresent();
        } catch (SQLException e) {
            throw new DatabaseException("Error updating system setting: " + settingKey, e);
        }
    }

    @Override
    public String getValueOrDefault(String settingKey, String defaultValue) {
        return findByKey(settingKey)
                .map(SystemSetting::getSettingValue)
                .orElse(defaultValue);
    }

    @Override
    public SystemSetting save(SystemSetting setting) {
        if (setting == null) {
            throw new IllegalArgumentException("SystemSetting cannot be null");
        }
        String sql = "INSERT INTO system_settings (setting_key, setting_value, description) VALUES (?, ?, ?) " +
                     "ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value, description = EXCLUDED.description";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setString(1, setting.getSettingKey());
            stmt.setString(2, setting.getSettingValue());
            stmt.setString(3, setting.getDescription());

            stmt.executeUpdate();
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    setting.setId(generatedKeys.getLong(1));
                }
            }
            return setting;
        } catch (SQLException e) {
            throw new DatabaseException("Error persisting setting: " + setting.getSettingKey(), e);
        }
    }

    @Override
    public boolean update(SystemSetting setting) {
        if (setting == null || setting.getSettingKey() == null) return false;
        return updateValue(setting.getSettingKey(), setting.getSettingValue());
    }

    @Override
    public boolean deleteById(Long id) {
        if (id == null) return false;
        String sql = "DELETE FROM system_settings WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DatabaseException("Error deleting setting with id: " + id, e);
        }
    }

    private SystemSetting mapRowToSetting(ResultSet rs) throws SQLException {
        SystemSetting s = new SystemSetting();
        s.setId(rs.getLong("id"));
        s.setSettingKey(rs.getString("setting_key"));
        s.setSettingValue(rs.getString("setting_value"));
        s.setDescription(rs.getString("description"));

        Timestamp updatedTs = rs.getTimestamp("updated_at");
        if (updatedTs != null) {
            s.setUpdatedAt(updatedTs.toLocalDateTime());
        }
        return s;
    }
}
