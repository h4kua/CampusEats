package com.campuseats.model;

import java.math.BigDecimal;

public class ItemSalesSummary {
    private String itemName;
    private int totalQty;
    private BigDecimal totalRevenue;

    public ItemSalesSummary() {}

    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }

    public int getTotalQty() { return totalQty; }
    public void setTotalQty(int totalQty) { this.totalQty = totalQty; }

    public BigDecimal getTotalRevenue() { return totalRevenue; }
    public void setTotalRevenue(BigDecimal totalRevenue) { this.totalRevenue = totalRevenue; }
}
