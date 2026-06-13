-- Reset all test order data and restart AUTO_INCREMENT counters.
-- USE ONLY in development — this deletes ALL order history.

SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE payments;
TRUNCATE TABLE notifications;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE cart_items;

SET FOREIGN_KEY_CHECKS = 1;
