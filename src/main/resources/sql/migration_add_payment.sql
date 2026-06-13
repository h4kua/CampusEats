-- Migration: Add payment support
-- Run this against your campuseats database before deploying the payment feature.

-- 1. Extend the orders.status ENUM to include AWAITING_PAYMENT
ALTER TABLE orders
    MODIFY COLUMN status ENUM(
        'AWAITING_PAYMENT',
        'PENDING',
        'CONFIRMED',
        'PREPARING',
        'READY',
        'COLLECTED',
        'CANCELLED'
    ) NOT NULL DEFAULT 'AWAITING_PAYMENT';

-- 2. Create the payments table
CREATE TABLE IF NOT EXISTS payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_id       INT            NOT NULL,
    amount         DECIMAL(10,2)  NOT NULL,
    method         ENUM('ALIPAY','WECHAT') NOT NULL,
    status         ENUM('PENDING','COMPLETED','FAILED','REFUNDED') NOT NULL DEFAULT 'PENDING',
    transaction_id VARCHAR(64)    UNIQUE,
    created_at     TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at        TIMESTAMP      NULL,

    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE
);
