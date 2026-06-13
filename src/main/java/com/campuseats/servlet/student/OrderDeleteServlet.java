package com.campuseats.servlet.student;

import com.campuseats.service.OrderService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Handles deletion of a completed order from a student's history.
 * Only COLLECTED and CANCELLED orders may be deleted.
 */
@WebServlet("/student/order/delete")
public class OrderDeleteServlet extends HttpServlet {

    private final OrderService orderService = new OrderService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");
        String orderIdParam = req.getParameter("orderId");

        if (orderIdParam == null) {
            resp.sendRedirect(req.getContextPath() + "/student/orders");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdParam);
            boolean deleted = orderService.deleteFromHistory(orderId, userId);
            req.getSession().setAttribute("flashMsg",
                deleted ? "Order #" + orderId + " removed from history."
                        : "Cannot delete order #" + orderId + ". Only completed or cancelled orders can be removed.");
        } catch (NumberFormatException e) {
            req.getSession().setAttribute("flashMsg", "Invalid order ID.");
        } catch (SQLException e) {
            req.getSession().setAttribute("flashMsg", "Error deleting order. Please try again.");
        }

        resp.sendRedirect(req.getContextPath() + "/student/orders");
    }
}
