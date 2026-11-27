# TOPS Technologies — Software Engineering (M5-A1)
## Section D: AI-Augmented Learning

### 1. Exact Prompt Given to the AI Tool

> Write a MySQL 8.x stored procedure named `get_restaurant_monthly_summary` that accepts `p_restaurant_id` (INT) and `p_month` (INT, 1-12) as input parameters. It should use a `SELECT` query with `GROUP BY` and aggregate functions (`COUNT`, `SUM`, `AVG`) to return total orders, total revenue, and average order value for that restaurant in that month. If the restaurant has no orders in that month, return a meaningful message instead of an empty result set.

### 2A. AI's Original Stored Procedure Code

```sql
DELIMITER //

CREATE PROCEDURE get_restaurant_monthly_summary_ai(
    IN p_restaurant_id INT,
    IN p_month INT
)
BEGIN
    DECLARE v_order_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_order_count
    FROM orders
    WHERE restaurant_id = p_restaurant_id
      AND MONTH(order_date) = p_month;

    IF v_order_count = 0 THEN
        SELECT CONCAT('No orders found for restaurant ID ', p_restaurant_id, ' in month ', p_month) AS message;
    ELSE
        SELECT
            restaurant_id,
            COUNT(order_id) AS total_orders,
            SUM(total_amount) AS total_revenue,
            AVG(total_amount) AS average_order_value
        FROM orders
        WHERE restaurant_id = p_restaurant_id
          AND MONTH(order_date) = p_month
        GROUP BY restaurant_id;
    END IF;
END //

DELIMITER ;
```

### 2B. Corrected & Improved Stored Procedure Code

```sql
DELIMITER //

CREATE PROCEDURE get_restaurant_monthly_summary_fixed(
    IN p_restaurant_id INT,
    IN p_month INT
)
BEGIN
    DECLARE v_restaurant_exists INT DEFAULT 0;
    DECLARE v_order_count INT DEFAULT 0;

    -- 1. Validate month range (1-12)
    IF p_month IS NULL OR p_month < 1 OR p_month > 12 THEN
        SELECT 'INVALID INPUT: Month must be between 1 and 12.' AS message;
    ELSE
        -- 2. Verify restaurant exists before querying orders
        SELECT COUNT(*) INTO v_restaurant_exists
        FROM restaurants
        WHERE restaurant_id = p_restaurant_id;

        IF v_restaurant_exists = 0 THEN
            SELECT CONCAT('INVALID INPUT: Restaurant ID ', p_restaurant_id, ' does not exist.') AS message;
        ELSE
            -- 3. Filter by both current YEAR and MONTH to avoid cross-year aggregation
            SELECT COUNT(*) INTO v_order_count
            FROM orders
            WHERE restaurant_id = p_restaurant_id
              AND YEAR(order_date) = YEAR(CURDATE())
              AND MONTH(order_date) = p_month;

            IF v_order_count = 0 THEN
                SELECT CONCAT(
                    'No orders found for Restaurant ID ', p_restaurant_id,
                    ' in month ', p_month, ' (', YEAR(CURDATE()), ').'
                ) AS message;
            ELSE
                SELECT
                    r.restaurant_id,
                    r.name AS restaurant_name,
                    p_month AS report_month,
                    COUNT(o.order_id) AS total_orders,
                    ROUND(SUM(o.total_amount), 2) AS total_revenue,
                    ROUND(AVG(o.total_amount), 2) AS average_order_value
                FROM restaurants r
                INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
                WHERE o.restaurant_id = p_restaurant_id
                  AND YEAR(o.order_date) = YEAR(CURDATE())
                  AND MONTH(o.order_date) = p_month
                GROUP BY r.restaurant_id, r.name;
            END IF;
        END IF;
    END IF;
END //

DELIMITER ;
```

### 3. Explanation of Changes & Why Improvement Was Needed

In the AI's original procedure, passing an out-of-range month (such as 0 or 15) or a non-existent restaurant_id silently returned a misleading 'No orders found' message, and filtering solely by MONTH(order_date) merged orders from the same calendar month across different years. I added input validation for p_month (1–12), verified restaurant existence against the restaurants table, scoped the query to YEAR(CURDATE()), joined the restaurant name cleanly under GROUP BY, and rounded monetary outputs to two decimal places.
