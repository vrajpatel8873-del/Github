-- Session 9, Task 2: SAVEPOINT and partial rollback
-- Note: no CREATE, ALTER or DROP inside the transaction - MySQL commits automatically on those.
USE canteen_db;

START TRANSACTION;

-- two good order lines
INSERT INTO orders (item_id, quantity, order_date) VALUES (3, 4, CURDATE());
INSERT INTO orders (item_id, quantity, order_date) VALUES (4, 2, CURDATE());

SAVEPOINT after_two_lines;

-- the mistaken third line: 500 plates
INSERT INTO orders (item_id, quantity, order_date) VALUES (4, 500, CURDATE());

-- undo only the work after the savepoint; the transaction is still open
ROLLBACK TO SAVEPOINT after_two_lines;

-- so COMMIT is still needed
COMMIT;

-- exactly two new order lines remain
SELECT * FROM orders;
