package com.campuseats.dao;

import com.campuseats.config.DBUtil;
import com.campuseats.model.DailySalesSummary;
import com.campuseats.model.ItemSalesSummary;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SalesReportDAO {

    /**
     * Append-only SQL fragment for period filtering.
     * Values are hardcoded — never derived from raw user input.
     */
    private String periodClause(String period) {
        return switch (period) {
            case "today" -> " AND DATE(o.created_at) = CURDATE()";
            case "week"  -> " AND o.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)";
            case "month" -> " AND o.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)";
            default      -> "";
        };
    }

    /** Total orders and revenue for a stall (excludes CANCELLED). */
    public long getTotalOrders(int stallId, String period) throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders o WHERE o.stall_id = ? AND o.status <> 'CANCELLED'"
                + periodClause(period);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : 0;
            }
        }
    }

    public BigDecimal getTotalRevenue(int stallId, String period) throws SQLException {
        String sql = "SELECT COALESCE(SUM(o.total_price), 0) FROM orders o WHERE o.stall_id = ? AND o.status <> 'CANCELLED'"
                + periodClause(period);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
            }
        }
    }

    /** Top N best-selling items by quantity within the period. */
    public List<ItemSalesSummary> getTopItems(int stallId, String period, int limit)
            throws SQLException {
        String sql = """
                SELECT m.name AS item_name,
                       SUM(oi.quantity) AS total_qty,
                       SUM(oi.quantity * oi.price) AS total_revenue
                FROM order_items oi
                JOIN orders     o ON oi.order_id = o.order_id
                JOIN menu_items m ON oi.item_id  = m.item_id
                WHERE o.stall_id = ? AND o.status <> 'CANCELLED'
                """ + periodClause(period).replace(" AND o.", " AND o.") + """
                GROUP BY m.item_id, m.name
                ORDER BY total_qty DESC
                LIMIT ?
                """;
        List<ItemSalesSummary> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ItemSalesSummary s = new ItemSalesSummary();
                    s.setItemName(rs.getString("item_name"));
                    s.setTotalQty(rs.getInt("total_qty"));
                    s.setTotalRevenue(rs.getBigDecimal("total_revenue"));
                    list.add(s);
                }
            }
        }
        return list;
    }

    /** Daily revenue for the last {@code days} days (always fixed window, ignores period). */
    public List<DailySalesSummary> getDailyRevenue(int stallId, int days) throws SQLException {
        String sql = """
                SELECT DATE(created_at) AS sale_date,
                       COUNT(*)         AS order_count,
                       COALESCE(SUM(total_price), 0) AS revenue
                FROM orders
                WHERE stall_id = ?
                  AND status <> 'CANCELLED'
                  AND created_at >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
                GROUP BY DATE(created_at)
                ORDER BY sale_date DESC
                """;
        List<DailySalesSummary> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, stallId);
            ps.setInt(2, days - 1);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DailySalesSummary d = new DailySalesSummary();
                    d.setSaleDate(rs.getString("sale_date"));
                    d.setOrderCount(rs.getInt("order_count"));
                    d.setRevenue(rs.getBigDecimal("revenue"));
                    list.add(d);
                }
            }
        }
        return list;
    }
}
