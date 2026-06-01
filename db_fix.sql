-- ============================================================
-- CampusEats DB Fix Script
-- Menyesuaikan schema dengan Java code
-- ============================================================

USE campuseats;

-- ============================================================
-- FIX 1: ROLE ENUM -> uppercase (Java code pakai STUDENT/OPERATOR/ADMIN)
-- ============================================================
-- Step 1a: Ganti ke VARCHAR sementara supaya bisa UPDATE nilai lama
ALTER TABLE users
    MODIFY COLUMN `role` VARCHAR(20) NOT NULL DEFAULT 'STUDENT';

-- Step 1b: Uppercase semua nilai yang sudah ada
UPDATE users SET `role` = UPPER(`role`);

-- Step 1c: Kembalikan ke ENUM dengan nilai uppercase
ALTER TABLE users
    MODIFY COLUMN `role` ENUM('STUDENT','OPERATOR','ADMIN') NOT NULL DEFAULT 'STUDENT';

-- ============================================================
-- FIX 2: orders.pickup_time -> TIMESTAMP NULL
-- (Java code: rs.getTimestamp("pickup_time") & ps.setTimestamp())
-- ============================================================
ALTER TABLE orders
    MODIFY COLUMN pickup_time TIMESTAMP NULL DEFAULT NULL;

-- ============================================================
-- FIX 3: Admin password -> BCrypt hash of 'admin123'
-- ============================================================
UPDATE users
SET `password` = '$2a$10$e7GOatlPUgwPCg7XtPC60OlXp1ZGZVV3YIHvP75EKgjhN07QVzxBS'
WHERE email = 'admin@campuseats.com';

-- ============================================================
-- FIX 4: cart_items - tambah UNIQUE key supaya tidak double entry
-- ============================================================
ALTER TABLE cart_items
    ADD CONSTRAINT uq_cart_user_item UNIQUE (user_id, item_id);

-- ============================================================
-- VERIFICATION: Tampilkan hasil akhir
-- ============================================================
SELECT 'users columns:' AS info;
DESCRIBE users;

SELECT 'orders pickup_time type:' AS info;
SELECT COLUMN_TYPE FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA='campuseats' AND TABLE_NAME='orders' AND COLUMN_NAME='pickup_time';

SELECT 'admin account:' AS info;
SELECT user_id, full_name, email, `role`, is_active,
       LEFT(`password`, 10) AS pwd_prefix
FROM users WHERE email='admin@campuseats.com';
