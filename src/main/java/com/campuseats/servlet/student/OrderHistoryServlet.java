package com.campuseats.servlet.student;

import com.campuseats.model.Order;
import com.campuseats.service.OrderService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@WebServlet("/student/orders")
public class OrderHistoryServlet extends HttpServlet {

    private final OrderService orderService = new OrderService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        // Flash success banner after payment
        String paidOrderId = req.getParameter("paid");
        if (paidOrderId != null) {
            req.setAttribute("paidOrderId", paidOrderId);
            req.getSession().removeAttribute("paymentSuccess"); // consumed
        }

        // Flash error/info from session
        String flashError = (String) req.getSession().getAttribute("flashError");
        if (flashError != null) {
            req.setAttribute("error", flashError);
            req.getSession().removeAttribute("flashError");
        }

        String flashMsg = (String) req.getSession().getAttribute("flashMsg");
        if (flashMsg != null) {
            req.setAttribute("flashMsg", flashMsg);
            req.getSession().removeAttribute("flashMsg");
        }

        // Detail view: ?orderId=X
        String orderIdParam = req.getParameter("orderId");
        if (orderIdParam != null) {
            try {
                int orderId = Integer.parseInt(orderIdParam);
                Optional<Order> orderOpt = orderService.getOrderDetail(orderId, userId);
                if (orderOpt.isPresent()) {
                    req.setAttribute("order", orderOpt.get());
                    req.getRequestDispatcher("/WEB-INF/views/student/order-detail.jsp")
                       .forward(req, resp);
                    return;
                }
            } catch (NumberFormatException | SQLException ignored) {
                // fall through to history list
            }
        }

        // History list
        try {
            List<Order> orders = orderService.getOrderHistory(userId);
            req.setAttribute("orders", orders);
        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load order history.");
        }
        req.getRequestDispatcher("/WEB-INF/views/student/order-history.jsp").forward(req, resp);
    }
}
