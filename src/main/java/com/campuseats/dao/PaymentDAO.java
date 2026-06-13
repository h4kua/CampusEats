package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.Payment;

import java.math.BigDecimal;
import java.sql.*;
import java.util.Optional;

public class PaymentDAO {

    /** Insert a PENDING payment record inside the caller's transaction. Returns generated payment_id. */
    public int insert(Connection conn, int orderId, BigDecimal amount, String method) throws SQLException {
        String sql = """
                INSERT INTO payments (order_id, amount, method, status)
                VALUES (?, ?, ?, 'PENDING')
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, orderId);
            ps.setBigDecimal(2, amount);
            ps.setString(3, method);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        throw new SQLException("Failed to obtain generated payment_id.");
    }

    /** Mark a payment COMPLETED and record the transaction ID and paid timestamp. */
    public boolean complete(Connection conn, int paymentId, String transactionId) throws SQLException {
        String sql = """
                UPDATE payments
                SET status = 'COMPLETED', transaction_id = ?, paid_at = NOW()
                WHERE payment_id = ? AND status = 'PENDING'
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, transactionId);
            ps.setInt(2, paymentId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Find the payment associated with an order. Returns empty if no payment exists. */
    public Optional<Payment> findByOrderId(int orderId) throws SQLException {
        String sql = "SELECT * FROM payments WHERE order_id = ? ORDER BY created_at DESC LIMIT 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return Optional.of(mapRow(rs));
            }
        }
        return Optional.empty();
    }

    private Payment mapRow(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setPaymentId(rs.getInt("payment_id"));
        p.setOrderId(rs.getInt("order_id"));
        p.setAmount(rs.getBigDecimal("amount"));
        p.setMethod(rs.getString("method"));
        p.setStatus(rs.getString("status"));
        p.setTransactionId(rs.getString("transaction_id"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setPaidAt(rs.getTimestamp("paid_at"));
        return p;
    }
}
