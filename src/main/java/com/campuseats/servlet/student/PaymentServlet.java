package com.campuseats.servlet.student;

import com.campuseats.model.Order;
import com.campuseats.model.Payment;
import com.campuseats.service.OrderService;
import com.campuseats.service.PaymentService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Optional;

@WebServlet("/student/payment")
public class PaymentServlet extends HttpServlet {

    private final OrderService   orderService   = new OrderService();
    private final PaymentService paymentService = new PaymentService();

    /** Show the payment page with order summary and payment method selection. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int userId = (int) req.getSession().getAttribute("userId");

        String orderIdParam = req.getParameter("orderId");
        if (orderIdParam == null) {
            resp.sendRedirect(req.getContextPath() + "/student/orders");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdParam);
            Optional<Order> orderOpt = orderService.getOrderDetail(orderId, userId);

            if (orderOpt.isEmpty() || !"AWAITING_PAYMENT".equals(orderOpt.get().getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/student/orders");
                return;
            }

            req.setAttribute("order", orderOpt.get());
            req.getRequestDispatcher("/WEB-INF/views/student/payment.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/student/orders");
        } catch (SQLException e) {
            req.setAttribute("error", "Unable to load order. Please try again.");
            req.getRequestDispatcher("/WEB-INF/views/student/payment.jsp").forward(req, resp);
        }
    }

    /** Process the chosen payment method (ALIPAY or WECHAT sandbox). */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        int userId = (int) req.getSession().getAttribute("userId");

        String orderIdParam = req.getParameter("orderId");
        String method       = req.getParameter("method");

        if (orderIdParam == null || (!"ALIPAY".equals(method) && !"WECHAT".equals(method))) {
            resp.sendRedirect(req.getContextPath() + "/student/orders");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdParam);
            Payment payment = paymentService.processPayment(orderId, userId, method);

            // Pass payment info to success display in order history
            req.getSession().setAttribute("paymentSuccess", payment);
            resp.sendRedirect(req.getContextPath() + "/student/orders?paid=" + orderId);

        } catch (IllegalStateException e) {
            req.getSession().setAttribute("flashError", e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/student/orders");
        } catch (SQLException e) {
            req.getSession().setAttribute("flashError", "Payment failed. Please try again.");
            resp.sendRedirect(req.getContextPath() + "/student/payment?orderId=" + orderIdParam);
        }
    }
}
