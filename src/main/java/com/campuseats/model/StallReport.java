package com.campuseats.model;

import java.math.BigDecimal;

public class StallReport {
    private String stallName;
    private long orderCount;
    private BigDecimal revenue;

    public String getStallName()              { return stallName; }
    public void setStallName(String v)        { this.stallName = v; }
    public long getOrderCount()               { return orderCount; }
    public void setOrderCount(long v)         { this.orderCount = v; }
    public BigDecimal getRevenue()            { return revenue; }
    public void setRevenue(BigDecimal v)      { this.revenue = v; }
}
