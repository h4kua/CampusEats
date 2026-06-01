package com.campuseats.salesreport.dao;

import com.campuseats.salesreport.dto.RegistrationTrend;
import com.campuseats.salesreport.dto.StallRevenue;
import com.campuseats.salesreport.dto.TopItem;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public class ReportDAO {

    private final JdbcTemplate jdbc;

    public ReportDAO(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Daily revenue per stall within date range (COLLECTED orders only). */
    public List<StallRevenue> getDailyRevenuePerStall(LocalDate start, LocalDate end) {
        String sql = """
                SELECT s.name AS stall_name,
                       DATE(o.created_at) AS sale_date,
                       COUNT(DISTINCT o.order_id) AS order_count,
                       SUM(oi.quantity * oi.price) AS revenue
                FROM orders o
                JOIN stalls s ON o.stall_id = s.stall_id
                JOIN order_items oi ON o.order_id = oi.order_id
                WHERE o.status = 'COLLECTED'
                  AND DATE(o.created_at) BETWEEN ? AND ?
                GROUP BY s.name, DATE(o.created_at)
                ORDER BY sale_date DESC, s.name
                """;
        return jdbc.query(sql,
                (rs, i) -> {
                    StallRevenue r = new StallRevenue();
                    r.setStallName(rs.getString("stall_name"));
                    r.setSaleDate(rs.getString("sale_date"));
                    r.setOrderCount(rs.getInt("order_count"));
                    r.setRevenue(rs.getBigDecimal("revenue"));
                    return r;
                },
                start.toString(), end.toString());
    }

    /** Top 10 selling items across all stalls within date range. */
    public List<TopItem> getTopItems(LocalDate start, LocalDate end) {
        String sql = """
                SELECT m.name AS item_name,
                       s.name AS stall_name,
                       SUM(oi.quantity) AS total_qty,
                       SUM(oi.quantity * oi.price) AS total_revenue
                FROM order_items oi
                JOIN menu_items m ON oi.item_id = m.item_id
                JOIN orders o ON oi.order_id = o.order_id
                JOIN stalls s ON o.stall_id = s.stall_id
                WHERE o.status <> 'CANCELLED'
                  AND DATE(o.created_at) BETWEEN ? AND ?
                GROUP BY m.item_id, m.name, s.name
                ORDER BY total_qty DESC
                LIMIT 10
                """;
        return jdbc.query(sql,
                (rs, i) -> {
                    TopItem t = new TopItem();
                    t.setItemName(rs.getString("item_name"));
                    t.setStallName(rs.getString("stall_name"));
                    t.setTotalQty(rs.getInt("total_qty"));
                    t.setTotalRevenue(rs.getBigDecimal("total_revenue"));
                    return t;
                },
                start.toString(), end.toString());
    }

    /** New student registrations grouped by day within date range. */
    public List<RegistrationTrend> getRegistrationTrend(LocalDate start, LocalDate end) {
        String sql = """
                SELECT DATE(created_at) AS reg_date, COUNT(*) AS count
                FROM users
                WHERE role = 'STUDENT'
                  AND DATE(created_at) BETWEEN ? AND ?
                GROUP BY DATE(created_at)
                ORDER BY reg_date DESC
                """;
        return jdbc.query(sql,
                (rs, i) -> {
                    RegistrationTrend t = new RegistrationTrend();
                    t.setRegDate(rs.getString("reg_date"));
                    t.setCount(rs.getInt("count"));
                    return t;
                },
                start.toString(), end.toString());
    }
}
