package com.eventsphere.servlet;

import com.eventsphere.dao.ActivityLogDAO;
import com.eventsphere.dao.ActivityLogDAOImpl;
import com.eventsphere.model.ActivityLog;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * Controller providing system audit telemetry and activity monitoring with pagination.
 */
@WebServlet(name = "AdminActivityServlet", urlPatterns = {"/admin/activity"})
public class AdminActivityServlet extends HttpServlet {

    private static final int DEFAULT_PAGE_SIZE = 15;
    private final ActivityLogDAO activityLogDAO;

    public AdminActivityServlet() {
        this.activityLogDAO = new ActivityLogDAOImpl();
    }

    public AdminActivityServlet(ActivityLogDAO activityLogDAO) {
        this.activityLogDAO = activityLogDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int page = 1;
        String pageParam = request.getParameter("page");
        if (pageParam != null && !pageParam.trim().isEmpty()) {
            try {
                page = Integer.parseInt(pageParam.trim());
                if (page < 1) page = 1;
            } catch (NumberFormatException ignored) {
                page = 1;
            }
        }

        int pageSize = DEFAULT_PAGE_SIZE;
        String sizeParam = request.getParameter("size");
        if (sizeParam != null && !sizeParam.trim().isEmpty()) {
            try {
                pageSize = Integer.parseInt(sizeParam.trim());
                if (pageSize < 5) pageSize = 5;
                if (pageSize > 100) pageSize = 100;
            } catch (NumberFormatException ignored) {
                pageSize = DEFAULT_PAGE_SIZE;
            }
        }

        int totalLogs = activityLogDAO.countTotalLogs();
        int totalPages = totalLogs > 0 ? (int) Math.ceil((double) totalLogs / pageSize) : 1;
        if (page > totalPages) page = totalPages;

        int offset = (page - 1) * pageSize;
        List<ActivityLog> logs = activityLogDAO.findPaginated(offset, pageSize);

        request.setAttribute("logs", logs);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalLogs", totalLogs);
        request.setAttribute("pageSize", pageSize);

        request.getRequestDispatcher("/WEB-INF/views/admin/activity.jsp").forward(request, response);
    }
}
