-- Session 8: Introduction to PL/SQL (stored procedures)
-- Run canteen_setup.sql first.
USE canteen_db;

-- Task 2: show_item_status - IF / ELSEIF / ELSE
DROP PROCEDURE IF EXISTS show_item_status;

DELIMITER $$
CREATE PROCEDURE show_item_status(IN p_item_id INT)
BEGIN
    DECLARE v_stock INT;

    SELECT stock INTO v_stock FROM menu_items WHERE item_id = p_item_id;

    IF v_stock = 0 THEN
        SELECT 'Out of stock' AS status;
    ELSEIF v_stock < 20 THEN
        SELECT 'Low stock' AS status;
    ELSE
        SELECT 'In stock' AS status;
    END IF;
END$$
DELIMITER ;

-- Set items 1, 2 and 3 to stock 0, 10 and 50, then call it for each
UPDATE menu_items SET stock = 0  WHERE item_id = 1;
UPDATE menu_items SET stock = 10 WHERE item_id = 2;
UPDATE menu_items SET stock = 50 WHERE item_id = 3;

CALL show_item_status(1);   -- Out of stock
CALL show_item_status(2);   -- Low stock
CALL show_item_status(3);   -- In stock

-- Task 3: restock_all - LOOP with a label and LEAVE, one UPDATE per pass
DROP PROCEDURE IF EXISTS restock_all;

DELIMITER $$
CREATE PROCEDURE restock_all(IN p_amount INT)
BEGIN
    DECLARE v_counter INT DEFAULT 1;

    my_loop: LOOP
        IF v_counter > 6 THEN
            LEAVE my_loop;
        END IF;

        UPDATE menu_items SET stock = stock + p_amount WHERE item_id = v_counter;

        SET v_counter = v_counter + 1;
    END LOOP my_loop;
END$$
DELIMITER ;

CALL restock_all(25);
SELECT * FROM menu_items;

-- Task 4: inventory_value - cursor with a CONTINUE HANDLER FOR NOT FOUND
-- Order inside the block must be: variables, then cursor, then handler.
DROP PROCEDURE IF EXISTS inventory_value;

DELIMITER $$
CREATE PROCEDURE inventory_value(OUT p_total DECIMAL(10,2))
BEGIN
    DECLARE v_price DECIMAL(6,2);
    DECLARE v_stock INT;
    DECLARE v_done  INT DEFAULT 0;

    DECLARE item_cur CURSOR FOR SELECT price, stock FROM menu_items;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    SET p_total = 0;

    OPEN item_cur;

    read_loop: LOOP
        FETCH item_cur INTO v_price, v_stock;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        SET p_total = p_total + (v_price * v_stock);
    END LOOP read_loop;

    CLOSE item_cur;
END$$
DELIMITER ;

CALL inventory_value(@total);
SELECT @total AS inventory_value_from_procedure;
SELECT SUM(price * stock) AS inventory_value_from_sum FROM menu_items;
