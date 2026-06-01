package com.campuseats.model;

import java.math.BigDecimal;

public class DailySalesSummary {
    private String saleDate;
    private int orderCount;
    private BigDecimal revenue;

    public DailySalesSummary() {}

    public String getSaleDate() { return saleDate; }
    public void setSaleDate(String saleDate) { this.saleDate = saleDate; }

    public int getOrderCount() { return orderCount; }
    public void setOrderCount(int orderCount) { this.orderCount = orderCount; }

    public BigDecimal getRevenue() { return revenue; }
    public void setRevenue(BigDecimal revenue) { this.revenue = revenue; }
}
