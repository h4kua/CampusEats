package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.CartItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO {

    /** Return all cart items for a user, joined to menu_items and stalls. */
    public List<CartItem> getCart(int userId) throws SQLException {
        String sql = """
                SELECT ci.cart_item_id, ci.user_id, ci.item_id, ci.quantity, ci.added_at,
                       m.name AS item_name, m.price AS item_price,
                       m.stall_id, s.name AS stall_name
                FROM cart_items ci
                JOIN menu_items m ON ci.item_id = m.item_id
                JOIN stalls     s ON m.stall_id  = s.stall_id
                WHERE ci.user_id = ?
                ORDER BY ci.added_at
                """;
        List<CartItem> items = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) items.add(mapRow(rs));
            }
        }
        return items;
    }

    /**
     * Return the stall_id of the existing cart items for this user,
     * or 0 if the cart is empty. Used to enforce single-stall-per-cart.
     */
    public int getStallIdFromCart(int userId) throws SQLException {
        String sql = """
                SELECT m.stall_id
                FROM cart_items ci
                JOIN menu_items m ON ci.item_id = m.item_id
                WHERE ci.user_id = ?
                LIMIT 1
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("stall_id");
            }
        }
        return 0;
    }

    /** Add item to cart, or increment quantity if already present. */
    public void addOrUpdateItem(int userId, int itemId, int quantityToAdd) throws SQLException {
        String checkSql = "SELECT cart_item_id, quantity FROM cart_items WHERE user_id = ? AND item_id = ?";
        try (Connection conn = DBUtil.getConnection()) {
            int existingId  = -1;
            int existingQty = 0;
            try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                ps.setInt(1, userId);
                ps.setInt(2, itemId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        existingId  = rs.getInt("cart_item_id");
                        existingQty = rs.getInt("quantity");
                    }
                }
            }
            if (existingId != -1) {
                String updateSql = "UPDATE cart_items SET quantity = ? WHERE cart_item_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                    ps.setInt(1, existingQty + quantityToAdd);
                    ps.setInt(2, existingId);
                    ps.executeUpdate();
                }
            } else {
                String insertSql = "INSERT INTO cart_items (user_id, item_id, quantity) VALUES (?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, itemId);
                    ps.setInt(3, quantityToAdd);
                    ps.executeUpdate();
                }
            }
        }
    }

    public void updateQuantity(int cartItemId, int userId, int newQuantity) throws SQLException {
        String sql = "UPDATE cart_items SET quantity = ? WHERE cart_item_id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, newQuantity);
            ps.setInt(2, cartItemId);
            ps.setInt(3, userId);
            ps.executeUpdate();
        }
    }

    public void removeItem(int cartItemId, int userId) throws SQLException {
        String sql = "DELETE FROM cart_items WHERE cart_item_id = ? AND user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cartItemId);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    /** Clear all cart items for a user — standalone, manages its own connection. */
    public void clearCart(int userId) throws SQLException {
        String sql = "DELETE FROM cart_items WHERE user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    /** Clear cart within an existing transaction — caller manages commit/rollback. */
    public void clearCart(Connection conn, int userId) throws SQLException {
        String sql = "DELETE FROM cart_items WHERE user_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    private CartItem mapRow(ResultSet rs) throws SQLException {
        CartItem item = new CartItem();
        item.setCartItemId(rs.getInt("cart_item_id"));
        item.setUserId(rs.getInt("user_id"));
        item.setItemId(rs.getInt("item_id"));
        item.setItemName(rs.getString("item_name"));
        item.setItemPrice(rs.getBigDecimal("item_price"));
        item.setStallId(rs.getInt("stall_id"));
        item.setStallName(rs.getString("stall_name"));
        item.setQuantity(rs.getInt("quantity"));
        item.setAddedAt(rs.getTimestamp("added_at"));
        return item;
    }
}
