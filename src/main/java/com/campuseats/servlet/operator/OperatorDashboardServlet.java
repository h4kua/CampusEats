package com.campuseats.servlet.operator;

import com.campuseats.model.Order;
import com.campuseats.model.Stall;
import com.campuseats.service.OperatorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@WebServlet("/operator/dashboard")
public class OperatorDashboardServlet extends HttpServlet {

    private final OperatorService operatorService = new OperatorService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int operatorId = (int) req.getSession().getAttribute("userId");

        String flashMsg = (String) req.getSession().getAttribute("flashMsg");
        if (flashMsg != null) {
            req.setAttribute("flashMsg", flashMsg);
            req.getSession().removeAttribute("flashMsg");
        }

        try {
            Optional<Stall> stallOpt = operatorService.getStallByOperator(operatorId);
            if (stallOpt.isEmpty()) {
                req.setAttribute("error",
                    "Akun Anda belum memiliki stall. Hubungi admin.");
                req.getRequestDispatcher("/WEB-INF/views/operator/dashboard.jsp")
                   .forward(req, resp);
                return;
            }
            Stall stall = stallOpt.get();
            List<Order> orders = operatorService.getOrdersWithItems(stall.getStallId());
            req.setAttribute("stall",  stall);
            req.setAttribute("orders", orders);
        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load data. Please try again later.");
        }
        req.getRequestDispatcher("/WEB-INF/views/operator/dashboard.jsp").forward(req, resp);
    }
}
