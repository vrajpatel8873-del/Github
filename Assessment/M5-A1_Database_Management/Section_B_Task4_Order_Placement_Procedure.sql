-- ============================================================================
-- TOPS TECHNOLOGIES | SOFTWARE ENGINEERING | ASSESSMENT: M5-A1
-- SECTION B - TASK 4: PL/SQL Order Placement Procedure with Transaction Control
-- Compatible with MySQL 8.x
-- ============================================================================

CREATE DATABASE IF NOT EXISTS foodapp_task4_db;
USE foodapp_task4_db;

DROP PROCEDURE IF EXISTS place_order;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS restaurants;

-- Supporting tables
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    wallet_balance DECIMAL(10,2) NOT NULL DEFAULT 0.00
);

CREATE TABLE restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    order_status VARCHAR(30) NOT NULL DEFAULT 'Confirmed',
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_task4_cust FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_task4_rest FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

-- Sample seed data
INSERT INTO customers (customer_name, wallet_balance) VALUES
('Patel Vraj', 1500.00),
('Riya Sharma', 300.00);

INSERT INTO restaurants (name, city) VALUES
('Swati Snacks', 'Ahmedabad'),
('Agashiye', 'Ahmedabad');

-- Stored procedure: place_order
DELIMITER //

CREATE PROCEDURE place_order(
    IN p_customer_id INT,
    IN p_restaurant_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_wallet_balance DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_restaurant_count INT DEFAULT 0;

    -- Rollback automatically on any unexpected SQL error
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR: Database exception occurred. Transaction rolled back.' AS status;
    END;

    START TRANSACTION;

    -- Lock the customer row for safe balance check and deduction
    SELECT wallet_balance INTO v_wallet_balance
    FROM customers
    WHERE customer_id = p_customer_id
    FOR UPDATE;

    SELECT COUNT(*) INTO v_restaurant_count
    FROM restaurants
    WHERE restaurant_id = p_restaurant_id;

    -- Validate inputs and check wallet balance
    IF v_wallet_balance IS NULL THEN
        ROLLBACK;
        SELECT 'FAILED: Customer does not exist. Transaction rolled back.' AS status;
    ELSEIF v_restaurant_count = 0 THEN
        ROLLBACK;
        SELECT 'FAILED: Restaurant does not exist. Transaction rolled back.' AS status;
    ELSEIF p_amount IS NULL OR p_amount <= 0 THEN
        ROLLBACK;
        SELECT 'FAILED: Order amount must be positive. Transaction rolled back.' AS status;
    ELSEIF v_wallet_balance < p_amount THEN
        ROLLBACK;
        SELECT
            'FAILED: Insufficient wallet balance. Transaction rolled back.' AS status,
            v_wallet_balance AS current_balance,
            p_amount AS required_amount;
    ELSE
        -- 1. Deduct amount from customer wallet
        UPDATE customers
        SET wallet_balance = wallet_balance - p_amount
        WHERE customer_id = p_customer_id;

        -- 2. Insert new order record
        INSERT INTO orders (customer_id, restaurant_id, amount, order_status, order_date)
        VALUES (p_customer_id, p_restaurant_id, p_amount, 'Confirmed', NOW());

        COMMIT;

        SELECT
            'SUCCESS: Order placed and wallet balance deducted.' AS status,
            LAST_INSERT_ID() AS order_id,
            (v_wallet_balance - p_amount) AS updated_wallet_balance;
    END IF;
END //

DELIMITER ;

-- Check initial customer balances before testing
SELECT * FROM customers;

-- TEST CASE 1: Valid order (Customer 1 has Rs 1500.00, orders Rs 650.00 -> COMMIT)
CALL place_order(1, 1, 650.00);

-- TEST CASE 2: Order exceeding wallet balance (Customer 2 has Rs 300.00, orders Rs 850.00 -> ROLLBACK)
CALL place_order(2, 2, 850.00);

-- Verify final database state (Customer 1 balance = 850.00, Customer 2 unchanged = 300.00, only 1 order inserted)
SELECT * FROM customers;
SELECT * FROM orders;
