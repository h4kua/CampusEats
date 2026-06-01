package com.campuseats.servlet.student;

import com.campuseats.dao.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/order/cancel")
public class CancelOrderServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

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
            boolean done = orderDAO.cancelOrder(orderId, userId);
            req.getSession().setAttribute("flashMsg",
                done ? "Order #" + orderId + " has been cancelled."
                     : "Cannot cancel order #" + orderId + ". It may no longer be PENDING.");
        } catch (NumberFormatException e) {
            req.getSession().setAttribute("flashMsg", "Invalid order ID.");
        } catch (SQLException e) {
            req.getSession().setAttribute("flashMsg", "Error cancelling order. Please try again.");
        }

        resp.sendRedirect(req.getContextPath() + "/student/orders");
    }
}
