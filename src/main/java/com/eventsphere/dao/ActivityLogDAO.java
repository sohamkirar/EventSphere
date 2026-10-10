package com.eventsphere.dao;

import com.eventsphere.model.ActivityLog;

import java.util.List;

/**
 * Data Access Object interface for audit logging and activity telemetry.
 */
public interface ActivityLogDAO extends GenericDAO<ActivityLog, Long> {

    /**
     * Appends an audit trail entry.
     *
     * @param userId      user performing the action (may be null for system actions)
     * @param action      action key (e.g. USER_CREATED, EVENT_APPROVED)
     * @param description descriptive details
     */
    void log(Long userId, String action, String description);

    /**
     * Retrieves the most recent activity logs.
     *
     * @param limit maximum records to retrieve
     * @return list of recent activity logs
     */
    List<ActivityLog> findRecent(int limit);

    /**
     * Retrieves a paginated slice of activity logs ordered by newest first.
     *
     * @param offset starting record offset
     * @param limit  page size
     * @return list of activity logs
     */
    List<ActivityLog> findPaginated(int offset, int limit);

    /**
     * Returns total count of audit log entries.
     *
     * @return total log count
     */
    int countTotalLogs();
}
