package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.Order;
import com.campuseats.model.OrderItem;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class OrderDAO {

    /**
     * Insert a new order within the caller's transaction connection.
     * Returns the generated order_id.
     */
    public int insert(Connection conn, int userId, int stallId,
                      BigDecimal totalPrice, Timestamp pickupTime) throws SQLException {
        String sql = """
                INSERT INTO orders (user_id, stall_id, total_price, status, pickup_time)
                VALUES (?, ?, ?, 'AWAITING_PAYMENT', ?)
                """;
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, userId);
            ps.setInt(2, stallId);
            ps.setBigDecimal(3, totalPrice);
            ps.setTimestamp(4, pickupTime); // nullable
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        throw new SQLException("Failed to obtain generated order_id.");
    }

    /** Insert one order line item within the caller's transaction connection. */
    public void insertOrderItem(Connection conn, int orderId, int itemId,
                                int quantity, BigDecimal price) throws SQLException {
        String sql = "INSERT INTO order_items (order_id, item_id, quantity, price) VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, itemId);
            ps.setInt(3, quantity);
            ps.setBigDecimal(4, price);
            ps.executeUpdate();
        }
    }

    /** Order history for a student, newest first, without line items. */
    public List<Order> findByUser(int userId) throws SQLException {
        String sql = """
                SELECT o.*, s.name AS stall_name
                FROM orders o
                JOIN stalls s ON o.stall_id = s.stall_id
                WHERE o.user_id = ?
                ORDER BY o.created_at DESC
                """;
        List<Order> orders = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) orders.add(mapOrderRow(rs));
            }
        }
        return orders;
    }

    /** Fetch a single order with its line items. Scoped to userId for security. */
    public Optional<Order> findByIdWithItems(int orderId, int userId) throws SQLException {
        String orderSql = """
                SELECT o.*, s.name AS stall_name
                FROM orders o
                JOIN stalls s ON o.stall_id = s.stall_id
                WHERE o.order_id = ? AND o.user_id = ?
                """;
        String itemsSql = """
                SELECT oi.*, m.name AS item_name
                FROM order_items oi
                JOIN menu_items m ON oi.item_id = m.item_id
                WHERE oi.order_id = ?
                """;
        try (Connection conn = DBUtil.getConnection()) {
            Order order = null;
            try (PreparedStatement ps = conn.prepareStatement(orderSql)) {
                ps.setInt(1, orderId);
                ps.setInt(2, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) order = mapOrderRow(rs);
                }
            }
            if (order == null) return Optional.empty();

            List<OrderItem> items = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(itemsSql)) {
                ps.setInt(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) items.add(mapItemRow(rs));
                }
            }
            order.setItems(items);
            return Optional.of(order);
        }
    }

    /** Active orders (not COLLECTED or CANCELLED) for a student, newest first. */
    public List<Order> findActiveByUser(int userId) throws SQLException {
        String sql = """
                SELECT o.*, s.name AS stall_name
                FROM orders o
                JOIN stalls s ON o.stall_id = s.stall_id
                WHERE o.user_id = ?
                  AND o.status NOT IN ('COLLECTED', 'CANCELLED')
                ORDER BY o.created_at DESC
                """;
        List<Order> orders = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) orders.add(mapOrderRow(rs));
            }
        }
        return orders;
    }

    /** Update order status within an existing transaction connection. */
    public void updateStatus(Connection conn, int orderId, String newStatus) throws SQLException {
        String sql = "UPDATE orders SET status = ? WHERE order_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    /** Cancel an AWAITING_PAYMENT or PENDING order. Only the owning student can cancel. */
    public boolean cancelOrder(int orderId, int userId) throws SQLException {
        String sql = """
                UPDATE orders SET status = 'CANCELLED'
                WHERE order_id = ? AND user_id = ? AND status IN ('AWAITING_PAYMENT','PENDING')
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Permanently removes a COLLECTED or CANCELLED order from the student's history.
     * Deletes child rows (notifications, order_items) first to satisfy FK constraints,
     * then removes the order itself — all inside a single transaction.
     *
     * @return true if the order was deleted; false if it wasn't found or isn't in a
     *         terminal status (COLLECTED / CANCELLED)
     */
    public boolean deleteFromHistory(int orderId, int userId) throws SQLException {
        // First verify the order exists, belongs to this user, and is in a terminal state
        String checkSql = """
                SELECT order_id FROM orders
                WHERE order_id = ? AND user_id = ?
                  AND status IN ('COLLECTED','CANCELLED')
                """;
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // Ownership + status guard
                try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                    }
                }

                // 1. Delete notifications referencing this order
                try (PreparedStatement ps = conn.prepareStatement(
                        "DELETE FROM notifications WHERE order_id = ?")) {
                    ps.setInt(1, orderId);
                    ps.executeUpdate();
                }

                // 2. Delete order line items
                try (PreparedStatement ps = conn.prepareStatement(
                        "DELETE FROM order_items WHERE order_id = ?")) {
                    ps.setInt(1, orderId);
                    ps.executeUpdate();
                }

                // 3. Delete the order record itself
                try (PreparedStatement ps = conn.prepareStatement(
                        "DELETE FROM orders WHERE order_id = ? AND user_id = ?")) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }

                conn.commit();
                return true;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    private Order mapOrderRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("order_id"));
        o.setUserId(rs.getInt("user_id"));
        o.setStallId(rs.getInt("stall_id"));
        o.setStallName(rs.getString("stall_name"));
        o.setTotalPrice(rs.getBigDecimal("total_price"));
        o.setStatus(rs.getString("status"));
        o.setPickupTime(rs.getTimestamp("pickup_time"));
        o.setCreatedAt(rs.getTimestamp("created_at"));
        return o;
    }

    private OrderItem mapItemRow(ResultSet rs) throws SQLException {
        OrderItem oi = new OrderItem();
        oi.setOrderItemId(rs.getInt("order_item_id"));
        oi.setOrderId(rs.getInt("order_id"));
        oi.setItemId(rs.getInt("item_id"));
        oi.setItemName(rs.getString("item_name"));
        oi.setQuantity(rs.getInt("quantity"));
        oi.setPrice(rs.getBigDecimal("price"));
        return oi;
    }
}
