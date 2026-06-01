package com.campuseats.service;

import com.campuseats.dao.SalesReportDAO;
import com.campuseats.model.DailySalesSummary;
import com.campuseats.model.ItemSalesSummary;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;
import java.util.List;
import java.util.Set;

public class SalesReportService {

    private static final Set<String> VALID_PERIODS = Set.of("today", "week", "month", "all");

    private final SalesReportDAO dao = new SalesReportDAO();

    /** Validates and normalises the period string. Defaults to "month". */
    public String normalisePeriod(String raw) {
        return VALID_PERIODS.contains(raw) ? raw : "month";
    }

    public long getTotalOrders(int stallId, String period) throws SQLException {
        return dao.getTotalOrders(stallId, period);
    }

    public BigDecimal getTotalRevenue(int stallId, String period) throws SQLException {
        return dao.getTotalRevenue(stallId, period);
    }

    public BigDecimal getAvgOrderValue(int stallId, String period) throws SQLException {
        long orders = dao.getTotalOrders(stallId, period);
        if (orders == 0) return BigDecimal.ZERO;
        return dao.getTotalRevenue(stallId, period)
                  .divide(BigDecimal.valueOf(orders), 2, RoundingMode.HALF_UP);
    }

    public List<ItemSalesSummary> getTopItems(int stallId, String period) throws SQLException {
        return dao.getTopItems(stallId, period, 5);
    }

    public List<DailySalesSummary> getDailyRevenue(int stallId) throws SQLException {
        return dao.getDailyRevenue(stallId, 7);
    }
}
