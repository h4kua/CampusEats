package com.campuseats.model;

import java.sql.Timestamp;

public class Stall {
    private int stallId;
    private int operatorId;
    private String operatorName;
    private String name;
    private String description;
    private boolean active;
    private Timestamp createdAt;

    public Stall() {}

    public int getStallId() { return stallId; }
    public void setStallId(int stallId) { this.stallId = stallId; }

    public int getOperatorId() { return operatorId; }
    public void setOperatorId(int operatorId) { this.operatorId = operatorId; }

    public String getOperatorName() { return operatorName; }
    public void setOperatorName(String operatorName) { this.operatorName = operatorName; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
