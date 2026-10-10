package com.eventsphere.dao;

import com.eventsphere.model.Notification;

import java.util.List;

/**
 * Data Access Object interface for attendee and system notifications.
 */
public interface NotificationDAO extends GenericDAO<Notification, Long> {

    /**
     * Retrieves notifications for a specific user, ordered newest first.
     *
     * @param userId user identifier
     * @return list of notifications
     */
    List<Notification> findByUserId(Long userId);

    /**
     * Counts unread notifications for a user.
     *
     * @param userId user identifier
     * @return unread notification count
     */
    int countUnreadByUserId(Long userId);

    /**
     * Marks all notifications as read for a user.
     *
     * @param userId user identifier
     * @return true if updated
     */
    boolean markAllAsRead(Long userId);
}
