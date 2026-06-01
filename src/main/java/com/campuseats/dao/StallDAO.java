package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.Stall;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class StallDAO {

    public List<Stall> findAllActive() throws SQLException {
        String sql = """
                SELECT s.*, u.full_name AS operator_name
                FROM stalls s
                JOIN users u ON s.operator_id = u.user_id
                WHERE s.is_active = TRUE
                ORDER BY s.name
                """;
        List<Stall> stalls = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                stalls.add(mapRow(rs));
            }
        }
        return stalls;
    }

    /** Find the stall owned by a specific operator (used for operator dashboard). */
    public Optional<Stall> findByOperatorId(int operatorId) throws SQLException {
        String sql = """
                SELECT s.*, u.full_name AS operator_name
                FROM stalls s
                JOIN users u ON s.operator_id = u.user_id
                WHERE s.operator_id = ? AND s.is_active = TRUE
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, operatorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return Optional.of(mapRow(rs));
            }
        }
        return Optional.empty();
    }

    public Optional<Stall> findById(int stallId) throws SQLException {
        String sql = """
                SELECT s.*, u.full_name AS operator_name
                FROM stalls s
                JOIN users u ON s.operator_id = u.user_id
                WHERE s.stall_id = ? AND s.is_active = TRUE
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(mapRow(rs));
                }
            }
        }
        return Optional.empty();
    }

    private Stall mapRow(ResultSet rs) throws SQLException {
        Stall stall = new Stall();
        stall.setStallId(rs.getInt("stall_id"));
        stall.setOperatorId(rs.getInt("operator_id"));
        stall.setOperatorName(rs.getString("operator_name"));
        stall.setName(rs.getString("name"));
        stall.setDescription(rs.getString("description"));
        stall.setActive(rs.getBoolean("is_active"));
        stall.setCreatedAt(rs.getTimestamp("created_at"));
        return stall;
    }
}
