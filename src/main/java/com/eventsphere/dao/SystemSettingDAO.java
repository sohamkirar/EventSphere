package com.eventsphere.dao;

import com.eventsphere.model.SystemSetting;

import java.util.List;
import java.util.Optional;

/**
 * Data Access Object interface for system settings management.
 */
public interface SystemSettingDAO extends GenericDAO<SystemSetting, Long> {

    /**
     * Finds a system setting by its unique configuration key.
     *
     * @param settingKey setting identifier key
     * @return Optional containing the setting if found, empty otherwise
     */
    Optional<SystemSetting> findByKey(String settingKey);

    /**
     * Updates the value of a system setting identified by key.
     *
     * @param settingKey   setting key
     * @param settingValue new configuration value
     * @return true if updated, false otherwise
     */
    boolean updateValue(String settingKey, String settingValue);

    /**
     * Returns setting value or a fallback default if not configured.
     *
     * @param settingKey   key
     * @param defaultValue fallback value
     * @return configured or default value
     */
    String getValueOrDefault(String settingKey, String defaultValue);
}
