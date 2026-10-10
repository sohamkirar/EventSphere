package com.eventsphere.dao;

import com.eventsphere.model.AdminStatisticsDTO;

/**
 * Data Access Object contract for calculating aggregate platform metrics.
 */
public interface AdminStatisticsDAO {

    /**
     * Executes SQL aggregate queries to compute live administrative statistics.
     *
     * @return populated {@link AdminStatisticsDTO}
     */
    AdminStatisticsDTO getPlatformStatistics();
}
