-- ============================================================================
-- TOPS TECHNOLOGIES | SOFTWARE ENGINEERING | ASSESSMENT: M5-A1
-- SECTION B - TASK 3: Multi-Table JOINs and Menu Summary View
-- Compatible with MySQL 8.x
-- ============================================================================

CREATE DATABASE IF NOT EXISTS foodapp_task3_db;
USE foodapp_task3_db;

DROP VIEW IF EXISTS restaurant_menu_summary;
DROP TABLE IF EXISTS menu_items;
DROP TABLE IF EXISTS restaurants;

-- 1. Create restaurants and menu_items tables linked via FOREIGN KEY on restaurant_id
CREATE TABLE restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL
);

CREATE TABLE menu_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    item_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(60) NOT NULL,
    CONSTRAINT fk_task3_menu_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
        ON DELETE CASCADE
);

-- 2. Insert at least 5 restaurants (6 inserted; restaurant_id 6 has NO menu items)
INSERT INTO restaurants (name, city) VALUES
('Swati Snacks', 'Ahmedabad'),
('Agashiye', 'Ahmedabad'),
('Sasumaa Gujarati Thali', 'Surat'),
('Mandap Restaurant', 'Vadodara'),
('Spice Villa', 'Gandhinagar'),
('Coastal Breeze Kitchen', 'Surat');

-- Insert at least 12 menu items (13 items across restaurants 1 to 5; restaurant 6 has none)
INSERT INTO menu_items (restaurant_id, item_name, price, category) VALUES
(1, 'Panki Chatni', 240.00, 'Starters'),
(1, 'Fada Ni Khichdi', 310.00, 'Main Course'),
(1, 'Handvo', 260.00, 'Snacks'),
(2, 'Heritage Gujarati Thali', 1250.00, 'Main Course'),
(2, 'Kesar Shrikhand', 280.00, 'Desserts'),
(2, 'Masala Chaas', 120.00, 'Beverages'),
(3, 'Deluxe Kathiyawadi Thali', 480.00, 'Main Course'),
(3, 'Bajra Rotla & Lasaniya Bataka', 290.00, 'Main Course'),
(4, 'Paneer Tikka Masala', 360.00, 'Main Course'),
(4, 'Garlic Butter Naan', 95.00, 'Breads'),
(4, 'Dal Makhani', 320.00, 'Main Course'),
(5, 'Veg Hakka Noodles', 250.00, 'Chinese'),
(5, 'Crispy Corn Chilli Pepper', 230.00, 'Starters');

-- 3. INNER JOIN query: restaurant name, item name, and price for all available items
SELECT
    r.name AS restaurant_name,
    m.item_name,
    m.price
FROM restaurants r
INNER JOIN menu_items m ON r.restaurant_id = m.restaurant_id
ORDER BY r.name, m.item_name;

-- 4. LEFT JOIN query: restaurants with no items also appear with NULL values in item columns
SELECT
    r.restaurant_id,
    r.name AS restaurant_name,
    r.city,
    m.item_id,
    m.item_name,
    m.price,
    m.category
FROM restaurants r
LEFT JOIN menu_items m ON r.restaurant_id = m.restaurant_id
ORDER BY r.restaurant_id, m.item_id;

-- 5. Create VIEW restaurant_menu_summary showing restaurant name, total items, and average price
CREATE OR REPLACE VIEW restaurant_menu_summary AS
SELECT
    r.name AS restaurant_name,
    COUNT(m.item_id) AS total_menu_items,
    ROUND(COALESCE(AVG(m.price), 0.00), 2) AS average_item_price
FROM restaurants r
LEFT JOIN menu_items m ON r.restaurant_id = m.restaurant_id
GROUP BY r.restaurant_id, r.name;

-- Query the summary view
SELECT * FROM restaurant_menu_summary;
