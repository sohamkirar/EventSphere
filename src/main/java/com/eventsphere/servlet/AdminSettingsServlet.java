package com.eventsphere.servlet;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.dao.SystemSettingDAO;
import com.eventsphere.dao.SystemSettingDAOImpl;
import com.eventsphere.model.SystemSetting;
import com.eventsphere.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Controller managing Admin System Settings inspection and updates.
 */
@WebServlet(name = "AdminSettingsServlet", urlPatterns = {"/admin/settings"})
public class AdminSettingsServlet extends HttpServlet {

    private final SystemSettingDAO settingDAO;
    private final ActivityLogDAO activityLogDAO;

    public AdminSettingsServlet() {
        this.settingDAO = new SystemSettingDAOImpl();
        this.activityLogDAO = new ActivityLogDAOImpl();
    }

    public AdminSettingsServlet(SystemSettingDAO settingDAO, ActivityLogDAO activityLogDAO) {
        this.settingDAO = settingDAO;
        this.activityLogDAO = activityLogDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<SystemSetting> settings = settingDAO.findAll();
        request.setAttribute("settings", settings);
        request.getRequestDispatcher("/WEB-INF/views/admin/settings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentAdmin = (session != null) ? (User) session.getAttribute("user") : null;
        Long adminId = (currentAdmin != null) ? currentAdmin.getId() : null;

        Map<String, String[]> paramMap = request.getParameterMap();
        int updatedCount = 0;

        for (Map.Entry<String, String[]> entry : paramMap.entrySet()) {
            String key = entry.getKey();
            if (key.startsWith("setting_")) {
                String actualKey = key.substring("setting_".length());
                String[] values = entry.getValue();
                String value = (values != null && values.length > 0) ? values[0].trim() : "";

                boolean updated = settingDAO.updateValue(actualKey, value);
                if (updated) {
                    updatedCount++;
                }
            }
        }

        activityLogDAO.log(adminId, "SETTINGS_UPDATED", "Admin updated " + updatedCount + " system configuration parameters.");
        request.getSession().setAttribute("successMessage", "System configurations updated successfully.");
        response.sendRedirect(request.getContextPath() + "/admin/settings");
    }
}
