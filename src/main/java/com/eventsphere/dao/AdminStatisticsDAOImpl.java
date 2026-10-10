package com.eventsphere.dao;

import com.eventsphere.exception.DatabaseException;
import com.eventsphere.model.AdminStatisticsDTO;
import com.eventsphere.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * JDBC implementation of {@link AdminStatisticsDAO} using SQL aggregate queries (COUNT, SUM, CASE).
 */
public class AdminStatisticsDAOImpl implements AdminStatisticsDAO {

    @Override
    public AdminStatisticsDTO getPlatformStatistics() {
        AdminStatisticsDTO stats = new AdminStatisticsDTO();

        // 1. User breakdown aggregate
        String sqlUsers = "SELECT COUNT(*) AS total_users, " +
                          "       COALESCE(SUM(CASE WHEN role = 'EVENT_ORGANIZER' THEN 1 ELSE 0 END), 0) AS total_organizers, " +
                          "       COALESCE(SUM(CASE WHEN role = 'ATTENDEE' THEN 1 ELSE 0 END), 0) AS total_attendees " +
                          "FROM users";

        // 2. Event breakdown aggregate
        String sqlEvents = "SELECT COUNT(*) AS total_events, " +
                           "       COALESCE(SUM(CASE WHEN status = 'PENDING' THEN 1 ELSE 0 END), 0) AS pending_events, " +
                           "       COALESCE(SUM(CASE WHEN status = 'APPROVED' THEN 1 ELSE 0 END), 0) AS approved_events, " +
                           "       COALESCE(SUM(CASE WHEN status = 'REJECTED' THEN 1 ELSE 0 END), 0) AS rejected_events " +
                           "FROM events";

        // 3. Registrations & Tickets Sold aggregates
        String sqlRegs = "SELECT COUNT(*) FROM registrations";
        String sqlTickets = "SELECT COALESCE(SUM(quantity - available_quantity), 0) FROM tickets";

        // 4. Revenue aggregate
        String sqlRevenue = "SELECT COALESCE(SUM(amount), 0) FROM ticket_purchases WHERE payment_status = 'COMPLETED'";

        try (Connection conn = DBConnection.getConnection()) {

            // Query 1: Users
            try (PreparedStatement stmt = conn.prepareStatement(sqlUsers);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalUsers(rs.getInt("total_users"));
                    stats.setTotalOrganizers(rs.getInt("total_organizers"));
                    stats.setTotalAttendees(rs.getInt("total_attendees"));
                }
            }

            // Query 2: Events
            try (PreparedStatement stmt = conn.prepareStatement(sqlEvents);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalEvents(rs.getInt("total_events"));
                    stats.setPendingEvents(rs.getInt("pending_events"));
                    stats.setApprovedEvents(rs.getInt("approved_events"));
                    stats.setRejectedEvents(rs.getInt("rejected_events"));
                }
            }

            // Query 3: Registrations
            try (PreparedStatement stmt = conn.prepareStatement(sqlRegs);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalRegistrations(rs.getInt(1));
                }
            }

            // Query 4: Tickets Sold
            try (PreparedStatement stmt = conn.prepareStatement(sqlTickets);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalTicketsSold(rs.getInt(1));
                }
            }

            // Query 5: Revenue
            try (PreparedStatement stmt = conn.prepareStatement(sqlRevenue);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    BigDecimal rev = rs.getBigDecimal(1);
                    stats.setTotalRevenue(rev != null ? rev : BigDecimal.ZERO);
                }
            }

        } catch (SQLException e) {
            throw new DatabaseException("Error computing aggregate platform statistics", e);
        }

        return stats;
    }
}
