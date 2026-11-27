USE canteen_db;
DROP TRIGGER IF EXISTS trg_reduce_stock;

-- Session 9, Task 3: let a trigger reduce the stock instead of place_order

DELIMITER $$
CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE menu_items SET stock = stock - NEW.quantity WHERE item_id = NEW.item_id;
END$$
DELIMITER ;

-- place_order again, WITHOUT the stock UPDATE (the trigger does it now)
DROP PROCEDURE IF EXISTS place_order;

DELIMITER $$
CREATE PROCEDURE place_order(IN p_item_id INT, IN p_qty INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Order failed' AS result;
    END;

    START TRANSACTION;
    INSERT INTO orders (item_id, quantity, order_date) VALUES (p_item_id, p_qty, CURDATE());
    COMMIT;
END$$
DELIMITER ;

-- Test: an order of 3 must drop the stock by exactly 3, not 6
SELECT item_id, stock FROM menu_items WHERE item_id = 2;   -- before
CALL place_order(2, 3);
SELECT item_id, stock FROM menu_items WHERE item_id = 2;   -- after: exactly 3 lower
