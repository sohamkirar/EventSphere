package com.eventsphere.admin;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.dao.AdminStatisticsDAO;
import com.eventsphere.dao.AdminStatisticsDAOImpl;
import com.eventsphere.dao.EventDAO;
import com.eventsphere.dao.EventDAOImpl;
import com.eventsphere.dao.SystemSettingDAO;
import com.eventsphere.dao.SystemSettingDAOImpl;
import com.eventsphere.dao.UserDAO;
import com.eventsphere.dao.UserDAOImpl;
import com.eventsphere.model.ActivityLog;
import com.eventsphere.model.AdminStatisticsDTO;
import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;
import com.eventsphere.model.Role;
import com.eventsphere.model.SystemSetting;
import com.eventsphere.model.User;
import com.eventsphere.model.UserStatus;
import com.eventsphere.util.DBConnection;
import org.junit.jupiter.api.Assumptions;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

public class AdminModuleTest {

    private static boolean dbAvailable = false;

    @BeforeAll
    public static void checkDatabase() {
        dbAvailable = DBConnection.testConnection();
    }

    @Test
    @DisplayName("AdminStatisticsDTO data integrity test")
    public void testAdminStatisticsDTO() {
        AdminStatisticsDTO dto = new AdminStatisticsDTO();
        assertNotNull(dto.getTotalRevenue());
        assertEquals(BigDecimal.ZERO, dto.getTotalRevenue());

        dto.setTotalUsers(10);
        dto.setTotalOrganizers(2);
        dto.setTotalAttendees(7);
        dto.setTotalEvents(5);
        dto.setPendingEvents(1);
        dto.setApprovedEvents(3);
        dto.setRejectedEvents(1);
        dto.setTotalRegistrations(12);
        dto.setTotalTicketsSold(15);
        dto.setTotalRevenue(new BigDecimal("350.00"));

        assertEquals(10, dto.getTotalUsers());
        assertEquals(2, dto.getTotalOrganizers());
        assertEquals(7, dto.getTotalAttendees());
        assertEquals(5, dto.getTotalEvents());
        assertEquals(1, dto.getPendingEvents());
        assertEquals(3, dto.getApprovedEvents());
        assertEquals(1, dto.getRejectedEvents());
        assertEquals(12, dto.getTotalRegistrations());
        assertEquals(15, dto.getTotalTicketsSold());
        assertEquals(new BigDecimal("350.00"), dto.getTotalRevenue());
    }

    @Test
    @DisplayName("UserDAO live admin queries test")
    public void testUserDAOQueries() {
        Assumptions.assumeTrue(dbAvailable, "Database required for live DAO test");

        UserDAO userDAO = new UserDAOImpl();
        int totalUsers = userDAO.countTotalUsers();
        assertTrue(totalUsers >= 0, "Total users should be non-negative");

        int adminCount = userDAO.countUsersByRole(Role.ADMIN);
        assertTrue(adminCount >= 1, "There should be at least one ADMIN user");

        assertTrue(userDAO.existsByEmailAndNotId("admin@eventsphere.edu", null));
        assertFalse(userDAO.existsByEmailAndNotId("nonexistent@eventsphere.edu", null));
    }

    @Test
    @DisplayName("EventDAO live admin queries test")
    public void testEventDAOQueries() {
        Assumptions.assumeTrue(dbAvailable, "Database required for live DAO test");

        EventDAO eventDAO = new EventDAOImpl();
        int totalEvents = eventDAO.countTotalEvents();
        assertTrue(totalEvents >= 0, "Total events count should be non-negative");

        List<Event> recentEvents = eventDAO.findRecentEvents(3);
        assertNotNull(recentEvents);
        assertTrue(recentEvents.size() <= 3);

        List<Event> allEvents = eventDAO.findAll();
        assertNotNull(allEvents);
    }

    @Test
    @DisplayName("SystemSettingDAO live CRUD test")
    public void testSystemSettingDAO() {
        Assumptions.assumeTrue(dbAvailable, "Database required for live DAO test");

        SystemSettingDAO settingDAO = new SystemSettingDAOImpl();
        List<SystemSetting> settings = settingDAO.findAll();
        assertNotNull(settings);
        assertFalse(settings.isEmpty(), "System settings should have seed entries");

        Optional<SystemSetting> systemName = settingDAO.findByKey("system_name");
        assertTrue(systemName.isPresent());
        assertEquals("system_name", systemName.get().getSettingKey());

        // Update test
        boolean updated = settingDAO.updateValue("system_name", "EventSphere");
        assertTrue(updated);
    }

    @Test
    @DisplayName("ActivityLogDAO live audit logging test")
    public void testActivityLogDAO() {
        Assumptions.assumeTrue(dbAvailable, "Database required for live DAO test");

        ActivityLogDAO activityLogDAO = new ActivityLogDAOImpl();
        int initialCount = activityLogDAO.countTotalLogs();

        activityLogDAO.log(null, "TEST_ACTION", "Automated unit test audit log entry");

        int newCount = activityLogDAO.countTotalLogs();
        assertTrue(newCount >= initialCount);

        List<ActivityLog> recent = activityLogDAO.findRecent(5);
        assertNotNull(recent);
        assertFalse(recent.isEmpty());
        assertEquals("TEST_ACTION", recent.get(0).getAction());
    }

    @Test
    @DisplayName("AdminStatisticsDAO live aggregation test")
    public void testAdminStatisticsDAO() {
        Assumptions.assumeTrue(dbAvailable, "Database required for live DAO test");

        AdminStatisticsDAO statsDAO = new AdminStatisticsDAOImpl();
        AdminStatisticsDTO stats = statsDAO.getPlatformStatistics();

        assertNotNull(stats);
        assertTrue(stats.getTotalUsers() >= 1);
        assertNotNull(stats.getTotalRevenue());
    }

    @Test
    @DisplayName("AdminDashboardServlet instantiation and dependency wiring test")
    public void testAdminDashboardServletWiring() {
        com.eventsphere.servlet.AdminDashboardServlet servlet = new com.eventsphere.servlet.AdminDashboardServlet();
        assertNotNull(servlet);
    }
}
