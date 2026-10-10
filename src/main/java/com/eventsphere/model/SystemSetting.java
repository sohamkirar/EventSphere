package com.eventsphere.model;

import java.time.LocalDateTime;

/**
 * Domain entity representing global system configurations.
 */
public class SystemSetting extends BaseEntity {

    private static final long serialVersionUID = 1L;

    private String settingKey;
    private String settingValue;
    private String description;

    public SystemSetting() {
        super();
    }

    public SystemSetting(Long id, String settingKey, String settingValue, String description) {
        super(id);
        this.settingKey = settingKey;
        this.settingValue = settingValue;
        this.description = description;
    }

    public SystemSetting(Long id, String settingKey, String settingValue, String description,
                         LocalDateTime createdAt, LocalDateTime updatedAt) {
        super(id, createdAt, updatedAt);
        this.settingKey = settingKey;
        this.settingValue = settingValue;
        this.description = description;
    }

    public String getSettingKey() {
        return settingKey;
    }

    public void setSettingKey(String settingKey) {
        this.settingKey = settingKey;
    }

    public String getSettingValue() {
        return settingValue;
    }

    public void setSettingValue(String settingValue) {
        this.settingValue = settingValue;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    @Override
    public String toString() {
        return "SystemSetting{" +
                "id=" + getId() +
                ", settingKey='" + settingKey + '\'' +
                ", settingValue='" + settingValue + '\'' +
                ", description='" + description + '\'' +
                '}';
    }
}
