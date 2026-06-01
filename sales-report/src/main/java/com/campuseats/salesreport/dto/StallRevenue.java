package com.campuseats.salesreport.dto;

import java.math.BigDecimal;

public class StallRevenue {
    private String stallName;
    private String saleDate;
    private BigDecimal revenue;
    private int orderCount;

    public String getStallName()    { return stallName; }
    public void setStallName(String v) { stallName = v; }

    public String getSaleDate()     { return saleDate; }
    public void setSaleDate(String v)  { saleDate = v; }

    public BigDecimal getRevenue()  { return revenue; }
    public void setRevenue(BigDecimal v) { revenue = v; }

    public int getOrderCount()      { return orderCount; }
    public void setOrderCount(int v)   { orderCount = v; }
}
