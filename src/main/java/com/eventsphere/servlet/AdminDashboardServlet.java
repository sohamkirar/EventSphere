package com.eventsphere.servlet;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.dao.AdminStatisticsDAO;
import com.eventsphere.dao.AdminStatisticsDAOImpl;
import com.eventsphere.dao.EventDAO;
import com.eventsphere.dao.EventDAOImpl;
import com.eventsphere.dao.SystemSettingDAO;
import com.eventsphere.dao.SystemSettingDAOImpl;
import com.eventsphere.model.ActivityLog;
import com.eventsphere.model.AdminStatisticsDTO;
import com.eventsphere.model.Event;
import com.eventsphere.model.EventStatus;
import com.eventsphere.model.SystemSetting;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Collections;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Controller serving the dynamic Administrator command center and dashboard.
 */
@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(AdminDashboardServlet.class.getName());

    private final AdminStatisticsDAO statisticsDAO;
    private final EventDAO eventDAO;
    private final ActivityLogDAO activityLogDAO;
    private final SystemSettingDAO settingDAO;

    public AdminDashboardServlet() {
        this.statisticsDAO = new AdminStatisticsDAOImpl();
        this.eventDAO = new EventDAOImpl();
        this.activityLogDAO = new ActivityLogDAOImpl();
        this.settingDAO = new SystemSettingDAOImpl();
    }

    public AdminDashboardServlet(AdminStatisticsDAO statisticsDAO, EventDAO eventDAO,
                                 ActivityLogDAO activityLogDAO, SystemSettingDAO settingDAO) {
        this.statisticsDAO = statisticsDAO;
        this.eventDAO = eventDAO;
        this.activityLogDAO = activityLogDAO;
        this.settingDAO = settingDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        AdminStatisticsDTO stats = null;
        List<Event> pendingEvents = Collections.emptyList();
        List<Event> recentEvents = Collections.emptyList();
        List<ActivityLog> recentLogs = Collections.emptyList();
        List<SystemSetting> settings = Collections.emptyList();

        try {
            stats = statisticsDAO.getPlatformStatistics();
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to load platform statistics for admin dashboard", e);
            stats = new AdminStatisticsDTO();
        }

        try {
            pendingEvents = eventDAO.findByStatus(EventStatus.PENDING);
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to load pending events for admin dashboard", e);
        }

        try {
            recentEvents = eventDAO.findRecentEvents(5);
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to load recent events for admin dashboard", e);
        }

        try {
            recentLogs = activityLogDAO.findRecent(6);
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to load recent logs for admin dashboard", e);
        }

        try {
            settings = settingDAO.findAll();
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to load system settings for admin dashboard", e);
        }

        request.setAttribute("stats", stats != null ? stats : new AdminStatisticsDTO());
        request.setAttribute("pendingEvents", pendingEvents != null ? pendingEvents : Collections.emptyList());
        request.setAttribute("recentEvents", recentEvents != null ? recentEvents : Collections.emptyList());
        request.setAttribute("recentLogs", recentLogs != null ? recentLogs : Collections.emptyList());
        request.setAttribute("settings", settings != null ? settings : Collections.emptyList());

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }
}
