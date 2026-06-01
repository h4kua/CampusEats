package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.Order;
import com.campuseats.model.OrderItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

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

    /**
     * Same ordering as findByStallOrdered but each Order also has its items
     * populated with dietary flags — all in one JOIN query.
     */
    public List<Order> findByStallOrderedWithItems(int stallId) throws SQLException {
        String sql = """
                SELECT o.order_id, o.user_id, o.stall_id, o.total_price,
                       o.status, o.pickup_time, o.created_at,
                       u.full_name AS user_name,
                       oi.order_item_id, oi.item_id, oi.quantity,
                       oi.price    AS item_price,
                       m.name      AS item_name,
                       m.is_vegetarian, m.is_halal, m.is_spicy
                FROM orders o
                JOIN users u ON o.user_id = u.user_id
                LEFT JOIN order_items oi ON o.order_id = oi.order_id
                LEFT JOIN menu_items  m  ON oi.item_id = m.item_id
                WHERE o.stall_id = ?
                ORDER BY FIELD(o.status,
                               'PENDING','CONFIRMED','PREPARING','READY',
                               'COLLECTED','CANCELLED'),
                         o.created_at DESC,
                         oi.order_item_id
                """;
        Map<Integer, Order> orderMap = new LinkedHashMap<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int orderId = rs.getInt("order_id");
                    Order order = orderMap.computeIfAbsent(orderId, id -> {
                        try { return mapRow(rs); } catch (SQLException e) {
                            throw new RuntimeException(e);
                        }
                    });
                    int orderItemId = rs.getInt("order_item_id");
                    if (orderItemId != 0) {
                        OrderItem oi = new OrderItem();
                        oi.setOrderItemId(orderItemId);
                        oi.setOrderId(orderId);
                        oi.setItemId(rs.getInt("item_id"));
                        oi.setItemName(rs.getString("item_name"));
                        oi.setQuantity(rs.getInt("quantity"));
                        oi.setPrice(rs.getBigDecimal("item_price"));
                        oi.setVegetarian(rs.getBoolean("is_vegetarian"));
                        oi.setHalal(rs.getBoolean("is_halal"));
                        oi.setSpicy(rs.getBoolean("is_spicy"));
                        order.getItems().add(oi);
                    }
                }
            }
        }
        return new ArrayList<>(orderMap.values());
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
