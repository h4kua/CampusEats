package com.campuseats.servlet.student;

import com.campuseats.service.OrderService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;

@WebServlet("/student/order/place")
public class OrderPlaceServlet extends HttpServlet {

    private final OrderService orderService = new OrderService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        // Optional pickup time from <input type="time"> (HH:mm)
        // Combines today's date with the student-selected time so the DB stores a full timestamp.
        Timestamp pickupTime = null;
        String pickupParam = req.getParameter("pickupTime");
        if (pickupParam != null && !pickupParam.isBlank()) {
            try {
                LocalTime time = LocalTime.parse(pickupParam);
                pickupTime = Timestamp.valueOf(LocalDateTime.of(LocalDate.now(), time));
            } catch (DateTimeParseException e) {
                // ignore — pickupTime stays null
            }
        }

        try {
            int orderId = orderService.placeOrder(userId, pickupTime);
            resp.sendRedirect(req.getContextPath() + "/student/payment?orderId=" + orderId);

        } catch (IllegalStateException e) {
            req.getSession().setAttribute("flashError", e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/student/cart");

        } catch (SQLException e) {
            req.getSession().setAttribute("flashError", "Failed to place order. Please try again.");
            resp.sendRedirect(req.getContextPath() + "/student/cart");
        }
    }
}
