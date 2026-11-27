-- Session 9, Task 1: place_order with a transaction and an error handler
-- Run canteen_setup.sql (and canteen_procedures.sql if you want the Session 8 stock levels) first.
USE canteen_db;

DROP PROCEDURE IF EXISTS place_order;

DELIMITER $$
CREATE PROCEDURE place_order(IN p_item_id INT, IN p_qty INT)
BEGIN
    -- The handler is declared before the statements of the block
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Order failed' AS result;
    END;

    START TRANSACTION;

    -- Insert into orders BEFORE updating stock
    INSERT INTO orders (item_id, quantity, order_date) VALUES (p_item_id, p_qty, CURDATE());

    UPDATE menu_items SET stock = stock - p_qty WHERE item_id = p_item_id;

    COMMIT;
END$$
DELIMITER ;

-- Test 1: item 1, quantity 2 - succeeds, stock drops by 2
SELECT item_id, item_name, stock FROM menu_items WHERE item_id = 1;
CALL place_order(1, 2);
SELECT item_id, item_name, stock FROM menu_items WHERE item_id = 1;

-- Test 2: unknown item 99 - foreign key fails, handler prints 'Order failed', no stock changes
SELECT SUM(stock) AS total_stock_before FROM menu_items;
CALL place_order(99, 1);
SELECT SUM(stock) AS total_stock_after FROM menu_items;
SELECT * FROM orders;
