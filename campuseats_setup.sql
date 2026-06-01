-- ============================================================
-- CampusEats — Complete Database Setup (CORRECTED)
-- Fixes applied vs original schema:
--   1. ROLE ENUM → uppercase (STUDENT/OPERATOR/ADMIN)
--   2. orders.pickup_time → TIMESTAMP NULL (was VARCHAR)
--   3. cart_items UNIQUE key on (user_id, item_id)
--   4. Admin password → BCrypt hash of 'admin123'
-- ============================================================

DROP DATABASE IF EXISTS campuseats;
CREATE DATABASE campuseats
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE campuseats;

-- ============================================================
-- TABLE: users
-- ============================================================
CREATE TABLE users (
    user_id    INT AUTO_INCREMENT PRIMARY KEY,
    full_name  VARCHAR(100)                         NOT NULL,
    email      VARCHAR(100)                         NOT NULL UNIQUE,
    `password` VARCHAR(255)                         NOT NULL,
    `role`     ENUM('STUDENT','OPERATOR','ADMIN')   NOT NULL DEFAULT 'STUDENT',
    is_active  BOOLEAN                              NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: stalls
-- ============================================================
CREATE TABLE stalls (
    stall_id    INT AUTO_INCREMENT PRIMARY KEY,
    operator_id INT          NOT NULL,
    `name`      VARCHAR(100) NOT NULL,
    description TEXT,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (operator_id) REFERENCES users(user_id)
);

-- ============================================================
-- TABLE: menu_items
-- ============================================================
CREATE TABLE menu_items (
    item_id       INT AUTO_INCREMENT PRIMARY KEY,
    stall_id      INT            NOT NULL,
    `name`        VARCHAR(100)   NOT NULL,
    description   TEXT,
    price         DECIMAL(10,2)  NOT NULL,
    category      VARCHAR(50),
    is_vegetarian BOOLEAN        DEFAULT FALSE,
    is_halal      BOOLEAN        DEFAULT FALSE,
    is_spicy      BOOLEAN        DEFAULT FALSE,
    is_available  BOOLEAN        DEFAULT TRUE,
    avg_rating    DECIMAL(3,2)   DEFAULT 0.00,
    created_at    TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (stall_id) REFERENCES stalls(stall_id)
);

-- ============================================================
-- TABLE: cart_items
-- ============================================================
CREATE TABLE cart_items (
    cart_item_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT NOT NULL,
    item_id      INT NOT NULL,
    quantity     INT NOT NULL DEFAULT 1,
    added_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_cart_user_item (user_id, item_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- ============================================================
-- TABLE: orders
-- FIX: pickup_time is TIMESTAMP NULL (Java uses Timestamp type)
-- ============================================================
CREATE TABLE orders (
    order_id    INT AUTO_INCREMENT PRIMARY KEY,
    user_id     INT                                                          NOT NULL,
    stall_id    INT                                                          NOT NULL,
    total_price DECIMAL(10,2)                                                NOT NULL,
    `status`    ENUM('PENDING','CONFIRMED','PREPARING','READY','COLLECTED','CANCELLED')
                DEFAULT 'PENDING',
    pickup_time TIMESTAMP NULL DEFAULT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)  REFERENCES users(user_id),
    FOREIGN KEY (stall_id) REFERENCES stalls(stall_id)
);

-- ============================================================
-- TABLE: order_items
-- ============================================================
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT           NOT NULL,
    item_id       INT           NOT NULL,
    quantity      INT           NOT NULL,
    price         DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id)  REFERENCES menu_items(item_id)
);

-- ============================================================
-- TABLE: reviews
-- ============================================================
CREATE TABLE reviews (
    review_id  INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT  NOT NULL,
    item_id    INT  NOT NULL,
    rating     INT  NOT NULL CHECK (rating BETWEEN 1 AND 5),
    `comment`  TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_item (user_id, item_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- ============================================================
-- TABLE: notifications
-- ============================================================
CREATE TABLE notifications (
    notif_id   INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT          NOT NULL,
    order_id   INT          NOT NULL,
    message    VARCHAR(255) NOT NULL,
    is_read    BOOLEAN      DEFAULT FALSE,
    created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)  REFERENCES users(user_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- ============================================================
-- SEED DATA
-- ============================================================

-- Admin account  (password = admin123)
INSERT INTO users (full_name, email, `password`, `role`)
VALUES ('Admin CampusEats', 'admin@campuseats.com',
        '$2a$10$e7GOatlPUgwPCg7XtPC60OlXp1ZGZVV3YIHvP75EKgjhN07QVzxBS',
        'ADMIN');

-- Sample operator account  (password = operator123)
INSERT INTO users (full_name, email, `password`, `role`)
VALUES ('John Operator', 'operator@campuseats.com',
        '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
        'OPERATOR');

-- Sample student account  (password = student123)
INSERT INTO users (full_name, email, `password`, `role`)
VALUES ('Alice Student', 'student@campuseats.com',
        '$2a$10$TKh8H1.PfQx37YgCzwiKb.KjNyWgaHb9cbcoQgdIVFlYg7B85tZt.',
        'STUDENT');

-- Sample stall (operator_id = 2 = John Operator)
INSERT INTO stalls (operator_id, `name`, description)
VALUES (2, 'Nasi & Lauk Corner', 'Rice, grilled chicken, vegetables, and daily specials.');

-- Sample menu items
INSERT INTO menu_items (stall_id, `name`, description, price, category, is_halal, is_available)
VALUES
    (1, 'Steamed Rice + Chicken', 'White rice with grilled chicken and sambal', 12.00, 'Main Course', TRUE, TRUE),
    (1, 'Vegetable Stir-fry Rice', 'Brown rice with seasonal vegetables', 10.00, 'Main Course', TRUE, TRUE),
    (1, 'Iced Tea',               'Freshly brewed sweet iced tea',           3.00,  'Drinks',      TRUE, TRUE),
    (1, 'Mineral Water',          'Bottled 600ml',                           2.00,  'Drinks',      TRUE, TRUE);

-- ============================================================
-- VERIFICATION
-- ============================================================
SELECT '✓ Tables created:' AS result;
SHOW TABLES;

SELECT '✓ Users seeded:' AS result;
SELECT user_id, full_name, email, `role`, is_active,
       LEFT(`password`, 7) AS pwd_prefix
FROM users;

SELECT '✓ Menu items seeded:' AS result;
SELECT item_id, `name`, price, is_available FROM menu_items;
