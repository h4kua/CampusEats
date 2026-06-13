package com.campuseats.servlet.operator;

import com.campuseats.service.OperatorService;
import com.campuseats.service.SalesReportService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/operator/report")
public class SalesReportServlet extends HttpServlet {

    private final OperatorService     operatorSvc = new OperatorService();
    private final SalesReportService  reportSvc   = new SalesReportService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int operatorId = (int) req.getSession().getAttribute("userId");

        try {
            var stallOpt = operatorSvc.getStallByOperator(operatorId);
            if (stallOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
                return;
            }
            int stallId = stallOpt.get().getStallId();

            String period = reportSvc.normalisePeriod(req.getParameter("period"));

            req.setAttribute("stall",       stallOpt.get());
            req.setAttribute("period",      period);
            req.setAttribute("totalOrders", reportSvc.getTotalOrders(stallId, period));
            req.setAttribute("totalRev",    reportSvc.getTotalRevenue(stallId, period));
            req.setAttribute("avgOrder",    reportSvc.getAvgOrderValue(stallId, period));
            req.setAttribute("topItems",    reportSvc.getTopItems(stallId, period));
            req.setAttribute("dailyRev",    reportSvc.getDailyRevenue(stallId));

        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load report. Please try again later.");
        }

        req.getRequestDispatcher("/WEB-INF/views/operator/report.jsp").forward(req, resp);
    }
}
