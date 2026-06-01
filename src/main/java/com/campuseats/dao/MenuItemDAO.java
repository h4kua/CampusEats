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
