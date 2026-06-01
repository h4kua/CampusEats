package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.Order;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OperatorOrderDAO {

    /**
     * All orders for a stall, prioritised by urgency:
     * PENDING first, then CONFIRMED, PREPARING, READY, then done states.
     */
    public List<Order> findByStallOrdered(int stallId) throws SQLException {
        String sql = """
                SELECT o.*, u.full_name AS user_name
                FROM orders o
                JOIN users u ON o.user_id = u.user_id
                WHERE o.stall_id = ?
                ORDER BY FIELD(o.status,
                               'PENDING','CONFIRMED','PREPARING','READY',
                               'COLLECTED','CANCELLED'),
                         o.created_at DESC
                """;
        List<Order> orders = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) orders.add(mapRow(rs));
            }
        }
        return orders;
    }

    /** Returns the user_id who placed this order, or -1 if not found. */
    public int getUserIdByOrder(int orderId) throws SQLException {
        String sql = "SELECT user_id FROM orders WHERE order_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("user_id") : -1;
            }
        }
    }

    /**
     * Update order status — scoped to stallId so operators cannot touch other stalls' orders.
     * Returns true if the row was actually updated.
     */
    public boolean updateStatus(int orderId, int stallId, String newStatus) throws SQLException {
        String sql = "UPDATE orders SET status=? WHERE order_id=? AND stall_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            ps.setInt(3, stallId);
            return ps.executeUpdate() > 0;
        }
    }

    private Order mapRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("order_id"));
        o.setUserId(rs.getInt("user_id"));
        o.setUserName(rs.getString("user_name"));
        o.setStallId(rs.getInt("stall_id"));
        o.setTotalPrice(rs.getBigDecimal("total_price"));
        o.setStatus(rs.getString("status"));
        o.setPickupTime(rs.getTimestamp("pickup_time"));
        o.setCreatedAt(rs.getTimestamp("created_at"));
        return o;
    }
}
