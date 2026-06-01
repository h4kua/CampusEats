package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.Review;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {

    /**
     * Returns true if the user has at least one COLLECTED order containing this item.
     * This is the purchase gate that qualifies a student to submit a review.
     */
    public boolean hasPurchased(int userId, int itemId) throws SQLException {
        String sql = """
                SELECT COUNT(*) FROM order_items oi
                JOIN orders o ON oi.order_id = o.order_id
                WHERE o.user_id = ? AND oi.item_id = ? AND o.status = 'COLLECTED'
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, itemId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Returns true if a review already exists for this user-item pair.
     * The DB also enforces UNIQUE(user_id, item_id) as a safety net.
     */
    public boolean hasReviewed(int userId, int itemId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM reviews WHERE user_id = ? AND item_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, itemId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public void insert(Review review) throws SQLException {
        String sql = "INSERT INTO reviews (user_id, item_id, rating, comment) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, review.getUserId());
            ps.setInt(2, review.getItemId());
            ps.setInt(3, review.getRating());
            ps.setString(4, review.getComment());
            ps.executeUpdate();
        }
    }

    /**
     * Recalculate and persist avg_rating for the given item immediately after
     * a new review is inserted.
     */
    public void updateAvgRating(int itemId) throws SQLException {
        String sql = """
                UPDATE menu_items
                SET avg_rating = (
                    SELECT COALESCE(AVG(rating), 0)
                    FROM reviews
                    WHERE item_id = ?
                )
                WHERE item_id = ?
                """;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, itemId);
            ps.setInt(2, itemId);
            ps.executeUpdate();
        }
    }

    /** All reviews for a menu item, newest first. */
    public List<Review> findByItem(int itemId) throws SQLException {
        String sql = """
                SELECT r.*, u.full_name AS user_name, m.name AS item_name
                FROM reviews r
                JOIN users      u ON r.user_id = u.user_id
                JOIN menu_items m ON r.item_id  = m.item_id
                WHERE r.item_id = ?
                ORDER BY r.created_at DESC
                """;
        List<Review> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, itemId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    private Review mapRow(ResultSet rs) throws SQLException {
        Review r = new Review();
        r.setReviewId(rs.getInt("review_id"));
        r.setUserId(rs.getInt("user_id"));
        r.setUserName(rs.getString("user_name"));
        r.setItemId(rs.getInt("item_id"));
        r.setItemName(rs.getString("item_name"));
        r.setRating(rs.getInt("rating"));
        r.setComment(rs.getString("comment"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        return r;
    }
}
