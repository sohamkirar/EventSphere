package com.eventsphere.servlet;

import com.eventsphere.dao.AdminStatisticsDAO;
import com.eventsphere.dao.AdminStatisticsDAOImpl;
import com.eventsphere.model.AdminStatisticsDTO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Controller providing system-wide aggregate platform metrics and statistics for administrators.
 */
@WebServlet(name = "AdminStatisticsServlet", urlPatterns = {"/admin/statistics"})
public class AdminStatisticsServlet extends HttpServlet {

    private final AdminStatisticsDAO statisticsDAO;

    public AdminStatisticsServlet() {
        this.statisticsDAO = new AdminStatisticsDAOImpl();
    }

    public AdminStatisticsServlet(AdminStatisticsDAO statisticsDAO) {
        this.statisticsDAO = statisticsDAO;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        AdminStatisticsDTO stats = statisticsDAO.getPlatformStatistics();
        request.setAttribute("stats", stats);

        request.getRequestDispatcher("/WEB-INF/views/admin/statistics.jsp").forward(request, response);
    }
}
