package com.campuseats.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class MenuItem {
    private int itemId;
    private int stallId;
    private String stallName;
    private String name;
    private String description;
    private BigDecimal price;
    private String category;
    private boolean vegetarian;
    private boolean halal;
    private boolean spicy;
    private boolean available;
    private double avgRating;
    private Timestamp createdAt;

    public MenuItem() {}

    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }

    public int getStallId() { return stallId; }
    public void setStallId(int stallId) { this.stallId = stallId; }

    public String getStallName() { return stallName; }
    public void setStallName(String stallName) { this.stallName = stallName; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public boolean isVegetarian() { return vegetarian; }
    public void setVegetarian(boolean vegetarian) { this.vegetarian = vegetarian; }

    public boolean isHalal() { return halal; }
    public void setHalal(boolean halal) { this.halal = halal; }

    public boolean isSpicy() { return spicy; }
    public void setSpicy(boolean spicy) { this.spicy = spicy; }

    public boolean isAvailable() { return available; }
    public void setAvailable(boolean available) { this.available = available; }

    public double getAvgRating() { return avgRating; }
    public void setAvgRating(double avgRating) { this.avgRating = avgRating; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
