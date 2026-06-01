package com.campuseats.servlet.admin;

import com.campuseats.service.SalesReportService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/report")
public class AdminSalesReportServlet extends HttpServlet {

    private final SalesReportService reportSvc = new SalesReportService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String period = reportSvc.normalisePeriod(req.getParameter("period"));
        req.setAttribute("period", period);

        try {
            req.setAttribute("totalOrders",  reportSvc.getTotalOrdersAll(period));
            req.setAttribute("totalRev",     reportSvc.getTotalRevenueAll(period));
            req.setAttribute("avgOrder",     reportSvc.getAvgOrderValueAll(period));
            req.setAttribute("topItems",     reportSvc.getTopItemsAll(period));
            req.setAttribute("dailyRev",     reportSvc.getDailyRevenueAll());
            req.setAttribute("stallReports", reportSvc.getAllStallsSummary(period));
        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load report data.");
        }

        req.getRequestDispatcher("/WEB-INF/views/admin/report.jsp").forward(req, resp);
    }
}
