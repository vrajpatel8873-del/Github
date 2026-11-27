-- ============================================================================
-- TOPS TECHNOLOGIES | SOFTWARE ENGINEERING | ASSESSMENT: M5-A1
-- SECTION C - MINI CAPSTONE PROJECT: Food Delivery Platform - Backend Database
-- File: integrated.sql
-- Compatible with MySQL 8.x
-- ============================================================================

CREATE DATABASE IF NOT EXISTS food_delivery_capstone;
USE food_delivery_capstone;

-- Clean reset for repeatable execution
DROP TRIGGER IF EXISTS after_order_insert;
DROP PROCEDURE IF EXISTS add_order;
DROP VIEW IF EXISTS restaurant_sales_summary;
DROP TABLE IF EXISTS order_audit;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS restaurants;

-- ============================================================================
-- 1. DDL: Create Core Tables & Audit Table with Primary Keys, Foreign Keys & NOT NULL
-- ============================================================================

CREATE TABLE restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL,
    cuisine_type VARCHAR(80) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE menu_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(120) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(60) NOT NULL,
    CONSTRAINT fk_cap_menu_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
        ON DELETE CASCADE
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    restaurant_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cap_orders_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id),
    CONSTRAINT fk_cap_orders_item
        FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

CREATE TABLE order_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    action VARCHAR(20) NOT NULL,
    log_time DATETIME NOT NULL
);

-- ============================================================================
-- 2. TRIGGER: after_order_insert logs every new order into order_audit
-- ============================================================================

DELIMITER //

CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_audit (order_id, restaurant_id, action, log_time)
    VALUES (NEW.order_id, NEW.restaurant_id, 'INSERT', NOW());
END //

DELIMITER ;

-- ============================================================================
-- 3. DML: Populate >= 3 Restaurants, >= 4 Menu Categories, and >= 15 Orders
-- ============================================================================

-- Insert 4 restaurants
INSERT INTO restaurants (name, city, cuisine_type) VALUES
('Swati Snacks', 'Ahmedabad', 'Gujarati'),
('Agashiye', 'Ahmedabad', 'Traditional Thali'),
('Sasumaa Gujarati Thali', 'Surat', 'Gujarati'),
('Mandap Restaurant', 'Vadodara', 'North Indian');

-- Insert 12 menu items spanning 5 distinct categories (Starters, Main Course, Breads & Rice, Desserts, Beverages)
INSERT INTO menu_items (restaurant_id, item_name, price, category) VALUES
(1, 'Panki Chatni', 240.00, 'Starters'),
(1, 'Fada Ni Khichdi', 310.00, 'Main Course'),
(1, 'Kesar Pista Shrikhand', 190.00, 'Desserts'),
(2, 'Royal Gujarati Thali', 1250.00, 'Main Course'),
(2, 'Dry Fruit Basundi', 290.00, 'Desserts'),
(2, 'Roasted Jeera Chaas', 120.00, 'Beverages'),
(3, 'Special Kathiyawadi Thali', 480.00, 'Main Course'),
(3, 'Bajra Rotla', 65.00, 'Breads & Rice'),
(3, 'Ghee Gud Churma', 180.00, 'Desserts'),
(4, 'Paneer Lababdar', 360.00, 'Main Course'),
(4, 'Tandoori Butter Roti', 55.00, 'Breads & Rice'),
(4, 'Hara Bhara Kabab', 280.00, 'Starters');

-- Insert 16 order records distributed across all 4 restaurants (automatically triggers after_order_insert)
INSERT INTO orders (customer_name, restaurant_id, item_id, quantity, total_amount, order_date) VALUES
('Aarav Patel', 1, 1, 2, 480.00, '2026-11-05 13:10:00'),
('Diya Shah', 1, 2, 3, 930.00, '2026-11-08 20:15:00'),
('Rohan Mehta', 1, 3, 2, 380.00, '2026-11-14 14:20:00'),
('Neha Desai', 1, 1, 4, 960.00, '2026-11-21 19:45:00'),
('Karan Joshi', 2, 4, 2, 2500.00, '2026-11-06 20:30:00'),
('Priya Nair', 2, 4, 3, 3750.00, '2026-11-11 21:00:00'),
('Vikram Rathod', 2, 5, 2, 580.00, '2026-11-17 20:10:00'),
('Sneha Trivedi', 2, 6, 4, 480.00, '2026-11-24 13:50:00'),
('Manish Parikh', 3, 7, 2, 960.00, '2026-11-07 13:25:00'),
('Ananya Pandya', 3, 7, 3, 1440.00, '2026-11-13 20:40:00'),
('Hardik Bhatt', 3, 8, 5, 325.00, '2026-11-19 14:00:00'),
('Kavita Solanki', 3, 9, 2, 360.00, '2026-11-25 21:15:00'),
('Jayesh Modi', 4, 10, 2, 720.00, '2026-11-09 20:05:00'),
('Pooja Chokshi', 4, 11, 6, 330.00, '2026-11-15 21:20:00'),
('Nikhil Vyas', 4, 12, 2, 560.00, '2026-11-22 19:30:00'),
('Meera Dave', 4, 10, 3, 1080.00, '2026-11-26 20:45:00');

-- ============================================================================
-- 4. VIEW: restaurant_sales_summary
-- ============================================================================

CREATE OR REPLACE VIEW restaurant_sales_summary AS
SELECT
    r.name AS restaurant_name,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0.00) AS total_revenue
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name;

-- ============================================================================
-- 5. STORED PROCEDURE: add_order
-- ============================================================================

DELIMITER //

CREATE PROCEDURE add_order(
    IN p_customer_name VARCHAR(100),
    IN p_restaurant_id INT,
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE v_restaurant_exists INT DEFAULT 0;
    DECLARE v_item_price DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_total_amount DECIMAL(10,2) DEFAULT 0.00;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR: Unexpected database error. Transaction rolled back.' AS status;
    END;

    START TRANSACTION;

    -- Validate restaurant exists
    SELECT COUNT(*) INTO v_restaurant_exists
    FROM restaurants
    WHERE restaurant_id = p_restaurant_id;

    IF v_restaurant_exists = 0 THEN
        ROLLBACK;
        SELECT CONCAT('FAILED: Restaurant ID ', p_restaurant_id, ' does not exist. Transaction rolled back.') AS status;
    ELSEIF p_quantity IS NULL OR p_quantity <= 0 THEN
        ROLLBACK;
        SELECT 'FAILED: Quantity must be greater than zero. Transaction rolled back.' AS status;
    ELSE
        -- Fetch menu item price belonging to the specified restaurant
        SELECT price INTO v_item_price
        FROM menu_items
        WHERE item_id = p_item_id AND restaurant_id = p_restaurant_id;

        IF v_item_price IS NULL THEN
            ROLLBACK;
            SELECT CONCAT('FAILED: Item ID ', p_item_id, ' not found for Restaurant ID ', p_restaurant_id, '. Transaction rolled back.') AS status;
        ELSE
            SET v_total_amount = v_item_price * p_quantity;

            INSERT INTO orders (customer_name, restaurant_id, item_id, quantity, total_amount, order_date)
            VALUES (p_customer_name, p_restaurant_id, p_item_id, p_quantity, v_total_amount, NOW());

            COMMIT;

            SELECT
                'SUCCESS: Order placed and audited.' AS status,
                LAST_INSERT_ID() AS order_id,
                p_customer_name AS customer_name,
                p_restaurant_id AS restaurant_id,
                p_item_id AS item_id,
                p_quantity AS quantity,
                v_total_amount AS total_amount;
        END IF;
    END IF;
END //

DELIMITER ;

-- ============================================================================
-- 6. VERIFICATION & TESTING
-- ============================================================================

-- View sales summary across restaurants
SELECT * FROM restaurant_sales_summary;

-- Test stored procedure: Valid order (Restaurant 1, Item 2 @ Rs 310 x 2 = Rs 620.00)
CALL add_order('Patel Vraj', 1, 2, 2);

-- Test stored procedure: Non-existent restaurant (Restaurant 99 -> ROLLBACK)
CALL add_order('Test User', 99, 1, 1);

-- Verify updated sales summary and audit log trigger output
SELECT * FROM restaurant_sales_summary;
SELECT * FROM order_audit ORDER BY audit_id DESC LIMIT 5;
