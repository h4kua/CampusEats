package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.MenuItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class MenuItemDAO {

    /**
     * Fetch available menu items for a stall with optional dietary filters
     * and keyword search. Uses parameterized queries to prevent SQL injection.
     */
    public List<MenuItem> findByStallWithFilters(int stallId,
                                                  boolean vegOnly,
                                                  boolean halalOnly,
                                                  String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder("""
                SELECT m.*, s.name AS stall_name
                FROM menu_items m
                JOIN stalls s ON m.stall_id = s.stall_id
                WHERE m.stall_id = ? AND m.is_available = TRUE
                """);

        List<Object> params = new ArrayList<>();
        params.add(stallId);

        if (vegOnly)   sql.append("AND m.is_vegetarian = TRUE ");
        if (halalOnly) sql.append("AND m.is_halal = TRUE ");

        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (m.name LIKE ? OR m.description LIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
        }

        sql.append("ORDER BY m.category, m.name");

        List<MenuItem> items = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    items.add(mapRow(rs));
                }
            }
        }
        return items;
    }

    /** All items for a stall (including unavailable) — for operator management view. */
    public List<MenuItem> findAllByStall(int stallId) throws SQLException {
        String sql = """
                SELECT m.*, s.name AS stall_name
                FROM menu_items m
                JOIN stalls s ON m.stall_id = s.stall_id
                WHERE m.stall_id = ?
                ORDER BY m.category, m.name
                """;
        List<MenuItem> items = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) items.add(mapRow(rs));
            }
        }
        return items;
    }

    /** Find a specific item scoped to a stall — used for ownership-safe edit forms. */
    public Optional<MenuItem> findByIdInStall(int itemId, int stallId) throws SQLException {
        String sql = """
                SELECT m.*, s.name AS stall_name
                FROM menu_items m
                JOIN stalls s ON m.stall_id = s.stall_id
                WHERE m.item_id = ? AND m.stall_id = ?
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, itemId);
            ps.setInt(2, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return Optional.of(mapRow(rs));
            }
        }
        return Optional.empty();
    }

    public void insert(MenuItem item) throws SQLException {
        String sql = """
                INSERT INTO menu_items
                    (stall_id, name, description, price, category,
                     is_vegetarian, is_halal, is_spicy, is_available)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, item.getStallId());
            ps.setString(2, item.getName());
            ps.setString(3, item.getDescription());
            ps.setBigDecimal(4, item.getPrice());
            ps.setString(5, item.getCategory());
            ps.setBoolean(6, item.isVegetarian());
            ps.setBoolean(7, item.isHalal());
            ps.setBoolean(8, item.isSpicy());
            ps.setBoolean(9, item.isAvailable());
            ps.executeUpdate();
        }
    }

    /** Update menu item — scoped to stallId for ownership enforcement. */
    public boolean update(MenuItem item, int stallId) throws SQLException {
        String sql = """
                UPDATE menu_items
                SET name=?, description=?, price=?, category=?,
                    is_vegetarian=?, is_halal=?, is_spicy=?, is_available=?
                WHERE item_id=? AND stall_id=?
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, item.getName());
            ps.setString(2, item.getDescription());
            ps.setBigDecimal(3, item.getPrice());
            ps.setString(4, item.getCategory());
            ps.setBoolean(5, item.isVegetarian());
            ps.setBoolean(6, item.isHalal());
            ps.setBoolean(7, item.isSpicy());
            ps.setBoolean(8, item.isAvailable());
            ps.setInt(9, item.getItemId());
            ps.setInt(10, stallId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Delete a menu item — scoped to stallId for ownership enforcement. */
    public boolean delete(int itemId, int stallId) throws SQLException {
        String sql = "DELETE FROM menu_items WHERE item_id = ? AND stall_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, itemId);
            ps.setInt(2, stallId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Toggle availability flag — scoped to stallId for ownership enforcement. */
    public boolean setAvailability(int itemId, int stallId, boolean available) throws SQLException {
        String sql = "UPDATE menu_items SET is_available=? WHERE item_id=? AND stall_id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, available);
            ps.setInt(2, itemId);
            ps.setInt(3, stallId);
            return ps.executeUpdate() > 0;
        }
    }

    public Optional<MenuItem> findById(int itemId) throws SQLException {
        String sql = """
                SELECT m.*, s.name AS stall_name
                FROM menu_items m
                JOIN stalls s ON m.stall_id = s.stall_id
                WHERE m.item_id = ? AND m.is_available = TRUE
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, itemId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
            }
        }
        return Optional.empty();
    }

    private MenuItem mapRow(ResultSet rs) throws SQLException {
        MenuItem item = new MenuItem();
        item.setItemId(rs.getInt("item_id"));
        item.setStallId(rs.getInt("stall_id"));
        item.setStallName(rs.getString("stall_name"));
        item.setName(rs.getString("name"));
        item.setDescription(rs.getString("description"));
        item.setPrice(rs.getBigDecimal("price"));
        item.setCategory(rs.getString("category"));
        item.setVegetarian(rs.getBoolean("is_vegetarian"));
        item.setHalal(rs.getBoolean("is_halal"));
        item.setSpicy(rs.getBoolean("is_spicy"));
        item.setAvailable(rs.getBoolean("is_available"));
        item.setAvgRating(rs.getDouble("avg_rating"));
        item.setCreatedAt(rs.getTimestamp("created_at"));
        return item;
    }
}
