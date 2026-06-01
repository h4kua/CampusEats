package com.campuseats.salesreport.dto;

import java.math.BigDecimal;

public class TopItem {
    private String itemName;
    private String stallName;
    private int totalQty;
    private BigDecimal totalRevenue;

    public String getItemName()     { return itemName; }
    public void setItemName(String v)  { itemName = v; }

    public String getStallName()    { return stallName; }
    public void setStallName(String v) { stallName = v; }

    public int getTotalQty()        { return totalQty; }
    public void setTotalQty(int v)     { totalQty = v; }

    public BigDecimal getTotalRevenue()       { return totalRevenue; }
    public void setTotalRevenue(BigDecimal v) { totalRevenue = v; }
}
