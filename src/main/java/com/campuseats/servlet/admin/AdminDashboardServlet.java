package com.campuseats.servlet.admin;

import com.campuseats.dao.OrderDAO;
import com.campuseats.dao.StallDAO;
import com.campuseats.dao.UserDAO;
import com.campuseats.config.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final UserDAO  userDAO  = new UserDAO();
    private final StallDAO stallDAO = new StallDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Consume flash messages
        HttpSession session = req.getSession();
        String flashMsg   = (String) session.getAttribute("flashMsg");
        String flashError = (String) session.getAttribute("flashError");
        if (flashMsg   != null) { req.setAttribute("flashMsg",   flashMsg);   session.removeAttribute("flashMsg"); }
        if (flashError != null) { req.setAttribute("flashError", flashError); session.removeAttribute("flashError"); }

        try {
            // KPI stats
            req.setAttribute("totalStudents",   userDAO.countByRole("STUDENT"));
            req.setAttribute("totalOperators",  userDAO.countByRole("OPERATOR"));
            req.setAttribute("totalStalls",     stallDAO.countActive());
            req.setAttribute("todayOrders",     countTodayOrders());
            req.setAttribute("todayRevenue",    getTodayRevenue());

            // Lists
            req.setAttribute("allUsers",  userDAO.findAll());
            req.setAttribute("allStalls", stallDAO.findAll());

            // Operators for stall-create dropdown
            req.setAttribute("operators",
                userDAO.findAll().stream()
                    .filter(u -> "OPERATOR".equals(u.getRole()))
                    .toList());

        } catch (Exception e) {
            req.setAttribute("error", "Failed to load dashboard data.");
        }

        req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
    }

    private long countTodayOrders() throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders WHERE DATE(created_at) = CURDATE()";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getLong(1) : 0;
        }
    }

    private BigDecimal getTodayRevenue() throws SQLException {
        String sql = """
                SELECT COALESCE(SUM(total_price), 0)
                FROM orders
                WHERE DATE(created_at) = CURDATE()
                  AND status <> 'CANCELLED'
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }
}
