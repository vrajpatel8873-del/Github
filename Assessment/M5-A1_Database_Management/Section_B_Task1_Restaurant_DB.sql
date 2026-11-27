-- ============================================================================
-- TOPS TECHNOLOGIES | SOFTWARE ENGINEERING | ASSESSMENT: M5-A1
-- SECTION B - TASK 1: Design and Populate a Restaurant Database
-- Compatible with MySQL 8.x
-- ============================================================================

-- 1. Create database foodapp_db and switch to it
CREATE DATABASE IF NOT EXISTS foodapp_db;
USE foodapp_db;

-- Reset tables cleanly if re-running the script
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS restaurants;

-- 2. Create restaurants table with required constraints
CREATE TABLE restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(80),
    cuisine_type VARCHAR(80),
    rating DECIMAL(3,1)
);

-- 3. Insert at least 6 restaurant records spanning at least 3 different cities
INSERT INTO restaurants (name, city, cuisine_type, rating) VALUES
('Swati Snacks', 'Ahmedabad', 'Gujarati', 4.6),
('Agashiye', 'Ahmedabad', 'Traditional Thali', 4.8),
('Sasumaa Gujarati Thali', 'Surat', 'Gujarati', 4.2),
('Mandap Restaurant', 'Vadodara', 'North Indian', 4.4),
('Spice Villa', 'Gandhinagar', 'Multi-Cuisine', 3.9),
('Urban Tadka Express', 'Surat', 'Fast Food', 3.5);

-- Verify initial records
SELECT * FROM restaurants;

-- 4. Update the rating of one restaurant using a WHERE condition
UPDATE restaurants
SET rating = 4.5
WHERE restaurant_id = 3;

-- 5. Delete one restaurant record using a WHERE condition
DELETE FROM restaurants
WHERE restaurant_id = 6;

-- 6. Retrieve all restaurants sorted by rating in descending order
SELECT
    restaurant_id,
    name,
    city,
    cuisine_type,
    rating
FROM restaurants
ORDER BY rating DESC;
