-- ============================================================================
-- TOPS TECHNOLOGIES | SOFTWARE ENGINEERING | ASSESSMENT: M5-A1
-- SECTION D - AI-AUGMENTED LEARNING: Monthly Restaurant Revenue Summary Procedure
-- Compatible with MySQL 8.x (Uses food_delivery_capstone database from Section C)
-- ============================================================================

USE food_delivery_capstone;

DROP PROCEDURE IF EXISTS get_restaurant_monthly_summary_ai;
DROP PROCEDURE IF EXISTS get_restaurant_monthly_summary_fixed;

-- ----------------------------------------------------------------------------
-- PART 1: Original AI-Generated Stored Procedure
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- PART 2: Manually Debugged & Improved Stored Procedure
-- ----------------------------------------------------------------------------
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

-- ----------------------------------------------------------------------------
-- PART 3: Test Execution Across Multiple Restaurant & Month Combinations
-- ----------------------------------------------------------------------------

-- Test 1: Restaurant 1 in Month 11 (November - has orders)
CALL get_restaurant_monthly_summary_fixed(1, 11);

-- Test 2: Restaurant 2 in Month 11 (November - has orders)
CALL get_restaurant_monthly_summary_fixed(2, 11);

-- Test 3: Restaurant 1 in Month 6 (June - valid restaurant, 0 orders in that month)
CALL get_restaurant_monthly_summary_fixed(1, 6);

-- Test 4: Invalid month input (Month 14 - caught by validation)
CALL get_restaurant_monthly_summary_fixed(1, 14);
