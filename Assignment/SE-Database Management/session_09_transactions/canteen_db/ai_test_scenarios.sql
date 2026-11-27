-- Session 9, Task 4: three test scenarios for the trigger and rollback code
-- Run these AFTER canteen_setup, canteen_procedures, canteen_place_order, canteen_transactions
-- and canteen_trigger, in that order, on a fresh canteen_db.
--
-- ChatGPT cannot run the database, so its predictions are guesses. Only the 'MySQL actual' lines
-- are real output. The 'MySQL actual' lines below come from my test run on MariaDB 10.11 (MySQL-
-- compatible) - re-run each scenario in Workbench and correct a line if your output differs.
-- Prompt used for the 'ChatGPT expected' lines is in README.md.
USE canteen_db;

-- ===== Scenario 1: normal order - the trigger must reduce stock exactly once =====
-- ChatGPT expected: <paste ChatGPT's prediction here>
-- MySQL actual: item 5 stock goes from 45 to 41 (drops by exactly 4); one new row in orders
SELECT item_id, stock FROM menu_items WHERE item_id = 5;
CALL place_order(5, 4);
SELECT item_id, stock FROM menu_items WHERE item_id = 5;

-- ===== Scenario 2: unknown item - handler must roll back and print 'Order failed' =====
-- ChatGPT expected: <paste ChatGPT's prediction here>
-- MySQL actual: prints 'Order failed'; total stock and the number of orders rows do not change
SELECT SUM(stock) AS total_stock_before, (SELECT COUNT(*) FROM orders) AS orders_before FROM menu_items;
CALL place_order(99, 1);
SELECT SUM(stock) AS total_stock_after, (SELECT COUNT(*) FROM orders) AS orders_after FROM menu_items;

-- ===== Scenario 3: ROLLBACK after the trigger has fired - stock must come back =====
-- ChatGPT expected: <paste ChatGPT's prediction here>
-- MySQL actual: item 6 stock is 75 before, 65 inside the transaction (trigger fired), 75 again after ROLLBACK
SELECT item_id, stock FROM menu_items WHERE item_id = 6;
START TRANSACTION;
INSERT INTO orders (item_id, quantity, order_date) VALUES (6, 10, CURDATE());
SELECT item_id, stock FROM menu_items WHERE item_id = 6;
ROLLBACK;
SELECT item_id, stock FROM menu_items WHERE item_id = 6;
