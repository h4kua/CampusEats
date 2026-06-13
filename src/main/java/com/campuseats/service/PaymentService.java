package com.campuseats.service;

import com.campuseats.config.DBUtil;
import com.campuseats.dao.OrderDAO;
import com.campuseats.dao.PaymentDAO;
import com.campuseats.model.Order;
import com.campuseats.model.Payment;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.Instant;
import java.util.Optional;
import java.util.concurrent.ThreadLocalRandom;

/**
 * Handles sandbox payment processing for Alipay and WeChat Pay.
 *
 * <p>In this campus context, real payment gateway integration (which requires
 * a merchant account, public HTTPS callback URL, and API credentials) is
 * replaced with a sandbox simulation that mirrors the same status transitions:
 *
 * <ol>
 *   <li>Order is created with status AWAITING_PAYMENT.</li>
 *   <li>Student selects ALIPAY or WECHAT → this service is called.</li>
 *   <li>A payments record is inserted (PENDING), immediately completed
 *       (COMPLETED), and the order advances to PENDING so operators can see it.</li>
 * </ol>
 * </p>
 */
public class PaymentService {

    private final PaymentDAO paymentDAO = new PaymentDAO();
    private final OrderDAO   orderDAO   = new OrderDAO();

    /**
     * Process payment for an order that is currently AWAITING_PAYMENT.
     *
     * <p>All DB writes execute inside one ACID transaction:
     * INSERT payments → UPDATE payments (COMPLETED) → UPDATE orders (PENDING).
     * Rolls back on any failure.
     *
     * @param orderId  the order to pay for
     * @param userId   the student who owns the order (ownership guard)
     * @param method   "ALIPAY" or "WECHAT"
     * @return the completed Payment record
     * @throws IllegalStateException if the order is not found, not owned by userId,
     *                               or not in AWAITING_PAYMENT status
     */
    public Payment processPayment(int orderId, int userId, String method) throws SQLException {
        // Verify order ownership and current status before opening the transaction
        Optional<Order> orderOpt = orderDAO.findByIdWithItems(orderId, userId);
        if (orderOpt.isEmpty()) {
            throw new IllegalStateException("Order not found.");
        }
        Order order = orderOpt.get();
        if (!"AWAITING_PAYMENT".equals(order.getStatus())) {
            throw new IllegalStateException("This order has already been paid or is no longer payable.");
        }

        String transactionId = generateTransactionId(method);

        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Create payment record (PENDING)
                int paymentId = paymentDAO.insert(conn, orderId, order.getTotalPrice(), method);

                // 2. Mark payment COMPLETED with a sandbox transaction ID
                paymentDAO.complete(conn, paymentId, transactionId);

                // 3. Advance order status to PENDING so operators can see it
                orderDAO.updateStatus(conn, orderId, "PENDING");

                conn.commit();

                // Return the completed payment for the success page
                Payment payment = new Payment();
                payment.setPaymentId(paymentId);
                payment.setOrderId(orderId);
                payment.setAmount(order.getTotalPrice());
                payment.setMethod(method);
                payment.setStatus("COMPLETED");
                payment.setTransactionId(transactionId);
                return payment;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    /** Retrieve the payment record for an order (for the payment page summary). */
    public Optional<Payment> getPaymentByOrder(int orderId) throws SQLException {
        return paymentDAO.findByOrderId(orderId);
    }

    /** Generates a sandbox transaction ID that looks realistic. */
    private String generateTransactionId(String method) {
        String prefix = "ALIPAY".equals(method) ? "ALI" : "WXP";
        long ts     = Instant.now().toEpochMilli();
        int  random = ThreadLocalRandom.current().nextInt(100000, 999999);
        return prefix + ts + random;
    }
}
