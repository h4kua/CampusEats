package com.campuseats.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class Payment {
    private int paymentId;
    private int orderId;
    private BigDecimal amount;
    private String method;       // ALIPAY | WECHAT
    private String status;       // PENDING | COMPLETED | FAILED | REFUNDED
    private String transactionId;
    private Timestamp createdAt;
    private Timestamp paidAt;

    public Payment() {}

    public int getPaymentId()             { return paymentId; }
    public void setPaymentId(int v)       { this.paymentId = v; }

    public int getOrderId()               { return orderId; }
    public void setOrderId(int v)         { this.orderId = v; }

    public BigDecimal getAmount()         { return amount; }
    public void setAmount(BigDecimal v)   { this.amount = v; }

    public String getMethod()             { return method; }
    public void setMethod(String v)       { this.method = v; }

    public String getStatus()             { return status; }
    public void setStatus(String v)       { this.status = v; }

    public String getTransactionId()      { return transactionId; }
    public void setTransactionId(String v){ this.transactionId = v; }

    public Timestamp getCreatedAt()       { return createdAt; }
    public void setCreatedAt(Timestamp v) { this.createdAt = v; }

    public Timestamp getPaidAt()          { return paidAt; }
    public void setPaidAt(Timestamp v)    { this.paidAt = v; }
}
