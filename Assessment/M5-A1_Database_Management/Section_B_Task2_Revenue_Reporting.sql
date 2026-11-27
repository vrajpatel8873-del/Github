-- ============================================================================
-- TOPS TECHNOLOGIES | SOFTWARE ENGINEERING | ASSESSMENT: M5-A1
-- SECTION B - TASK 2: Aggregate Revenue Reporting on Orders
-- Compatible with MySQL 8.x
-- ============================================================================

CREATE DATABASE IF NOT EXISTS foodapp_db;
USE foodapp_db;

-- Ensure parent restaurants table exists if Task 2 is executed standalone
CREATE TABLE IF NOT EXISTS restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(80),
    cuisine_type VARCHAR(80),
    rating DECIMAL(3,1)
);

INSERT IGNORE INTO restaurants (restaurant_id, name, city, cuisine_type, rating) VALUES
(1, 'Swati Snacks', 'Ahmedabad', 'Gujarati', 4.6),
(2, 'Agashiye', 'Ahmedabad', 'Traditional Thali', 4.8),
(3, 'Sasumaa Gujarati Thali', 'Surat', 'Gujarati', 4.5),
(4, 'Mandap Restaurant', 'Vadodara', 'North Indian', 4.4),
(5, 'Spice Villa', 'Gandhinagar', 'Multi-Cuisine', 3.9);

-- 1. Create orders table
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    order_date DATETIME NOT NULL,
    CONSTRAINT fk_task2_orders_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

-- 2. Insert at least 12 orders distributed across at least 4 restaurants (14 orders across 5 restaurants)
INSERT INTO orders (restaurant_id, customer_name, total_amount, order_date) VALUES
(1, 'Aarav Patel', 1450.00, '2026-11-10 13:15:00'),
(1, 'Diya Shah', 1800.00, '2026-11-12 20:30:00'),
(1, 'Rohan Mehta', 1600.00, '2026-11-18 14:10:00'),
(1, 'Neha Desai', 1750.00, '2026-11-24 21:00:00'),
(2, 'Karan Joshi', 2600.00, '2026-11-11 20:00:00'),
(2, 'Priya Nair', 2800.00, '2026-11-16 21:15:00'),
(2, 'Vikram Rathod', 2400.00, '2026-11-25 19:45:00'),
(3, 'Sneha Trivedi', 1100.00, '2026-11-13 13:40:00'),
(3, 'Manish Parikh', 1050.00, '2026-11-19 20:20:00'),
(3, 'Ananya Pandya', 1150.00, '2026-11-23 14:05:00'),
(4, 'Hardik Bhatt', 2750.00, '2026-11-14 21:10:00'),
(4, 'Kavita Solanki', 2900.00, '2026-11-26 20:50:00'),
(5, 'Jayesh Modi', 950.00, '2026-11-15 19:30:00'),
(5, 'Pooja Chokshi', 1050.00, '2026-11-27 13:20:00');

-- 3. Query: Total revenue and average order value per restaurant
SELECT
    r.restaurant_id,
    r.name AS restaurant_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS average_order_value
FROM restaurants r
INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name
ORDER BY total_revenue DESC;

-- 4. Query using HAVING: List only restaurants whose total revenue exceeds Rs 5,000
SELECT
    r.restaurant_id,
    r.name AS restaurant_name,
    SUM(o.total_amount) AS total_revenue
FROM restaurants r
INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name
HAVING SUM(o.total_amount) > 5000
ORDER BY total_revenue DESC;

-- 5. Query: Retrieve the 5 most recent orders using ORDER BY and LIMIT
SELECT
    order_id,
    restaurant_id,
    customer_name,
    total_amount,
    order_date
FROM orders
ORDER BY order_date DESC, order_id DESC
LIMIT 5;
