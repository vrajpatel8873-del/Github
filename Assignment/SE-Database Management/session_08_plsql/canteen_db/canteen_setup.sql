DROP DATABASE IF EXISTS canteen_db;

-- Session 8: canteen_db setup
CREATE DATABASE canteen_db;
USE canteen_db;

-- menu_items must exist before orders (orders has a foreign key to it)
CREATE TABLE menu_items (
    item_id   INT PRIMARY KEY,
    item_name VARCHAR(50) NOT NULL,
    price     DECIMAL(6,2) NOT NULL,
    stock     INT NOT NULL
);

CREATE TABLE orders (
    order_id   INT AUTO_INCREMENT PRIMARY KEY,
    item_id    INT NOT NULL,
    quantity   INT NOT NULL,
    order_date DATE,
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- 6 fictional items: prices Rs 10 to Rs 80, stock 20 to 100
INSERT INTO menu_items (item_id, item_name, price, stock) VALUES
    (1, 'Samosa',      15.00, 100),
    (2, 'Masala Chai', 10.00,  80),
    (3, 'Sandwich',    40.00,  60),
    (4, 'Veg Thali',   80.00,  30),
    (5, 'Pasta',       60.00,  20),
    (6, 'Cold Coffee', 30.00,  50);

SELECT * FROM menu_items;
