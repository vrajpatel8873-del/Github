# TOPS Technologies — Software Engineering (M5-A1)
## Section A: Concept Application

### Section A — Scenario 1: Database Constraints & Referential Integrity

**Analysis & Design Justification:** To enforce entity integrity, domain validity, and referential integrity across the food delivery schema (restaurants, menu_items, and customer_orders), the following constraints should be applied:

- **restaurants.restaurant_id (PRIMARY KEY, AUTO_INCREMENT):** Uniquely identifies every restaurant record and guarantees non-null uniqueness, preventing duplicate restaurant entries and enabling reliable indexing for lookups and joins.
- **restaurants.name (NOT NULL):** Ensures every restaurant has a valid display name in the application catalog; a restaurant record without a name is unusable for customers and order receipts.
- **menu_items.restaurant_id (FOREIGN KEY -> restaurants.restaurant_id, NOT NULL):** Links every menu item to an existing parent restaurant and prevents standalone (unowned) menu items from being inserted.
- **customer_orders.order_id (PRIMARY KEY, AUTO_INCREMENT) & customer_orders.total_amount (NOT NULL):** Guarantees each order has a unique tracking identifier and a valid billing total rather than an undefined NULL amount.

**Impact / Integrity Risk:** If these constraints were omitted: (1) Duplicate or NULL primary keys would make it impossible to distinguish between two restaurants or orders during updates/cancellations; (2) Missing FOREIGN KEY constraints would create orphaned records—such as menu items or orders referencing a non-existent or deleted restaurant_id; and (3) Missing NOT NULL constraints would allow incomplete records (e.g., nameless restaurants or orders with NULL total_amount), causing billing errors and broken UI views.

```sql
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
    CONSTRAINT fk_menu_rest FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);
```

---

### Section A — Scenario 2: Importance of the WHERE Clause in DML Statements

**Analysis & Design Justification:** In Data Manipulation Language (DML) operations such as UPDATE and DELETE, the WHERE clause acts as a row-level filter that restricts modifications strictly to rows meeting specific business conditions:

- **In the UPDATE statement:** The WHERE clause targets only stale orders where status = 'Pending' AND order_date < NOW() - INTERVAL 7 DAY, leaving active, delivered, or recent orders untouched.
- **In the DELETE statement:** The WHERE clause restricts deletion exclusively to items where availability_status = 'Unavailable' AND restaurant_id IN (SELECT restaurant_id FROM restaurants WHERE status = 'Closed'), preserving active menus of operational restaurants.

**Impact / Integrity Risk:** Executing an UPDATE without a proper WHERE clause modifies every single row in the orders table—turning all historical 'Delivered' and brand-new 'Pending' orders into 'Cancelled'. Executing a DELETE without a WHERE clause wipes out the entire menu_items table across all restaurants on the platform, resulting in catastrophic data loss and immediate service downtime (especially when autocommit is enabled).

```sql
-- Safe UPDATE with compound WHERE filter
UPDATE orders
SET status = 'Cancelled'
WHERE status = 'Pending'
  AND order_date < (NOW() - INTERVAL 7 DAY);

-- Safe DELETE targeting only unavailable items of closed restaurants
DELETE FROM menu_items
WHERE status = 'Unavailable'
  AND restaurant_id IN (
      SELECT restaurant_id FROM restaurants WHERE is_closed = 1
  );
```

---

### Section A — Scenario 3: Aggregate Functions, GROUP BY, and HAVING vs. WHERE

**Analysis & Design Justification:** To generate a monthly restaurant-level revenue dashboard filtered by order volume, the query combines date filtering, grouping, aggregate calculations, and post-aggregation filtering:

- **Clauses & Aggregate Functions Used:** WHERE filters raw orders to the current month before grouping; GROUP BY r.restaurant_id, r.name partitions rows per restaurant; COUNT(o.order_id) computes total orders; SUM(o.total_amount) computes total revenue; AVG(o.total_amount) computes average order value; and HAVING COUNT(o.order_id) > 20 filters the grouped restaurant summaries.
- **Why HAVING Must Be Used Instead of WHERE:** In SQL's logical execution order, WHERE is evaluated before GROUP BY on individual ungrouped rows—at that stage, aggregate values like COUNT(o.order_id) do not exist yet, so using an aggregate inside WHERE throws a syntax/semantic error (Invalid use of group function). HAVING is evaluated after GROUP BY and aggregation, allowing conditions on grouped summary metrics.

**Impact / Integrity Risk:** Using WHERE for pre-aggregation row filtering (current month) and HAVING for post-aggregation group filtering (> 20 orders) ensures both accurate monthly scope and valid SQL execution.

```sql
SELECT
    r.restaurant_id,
    r.name AS restaurant_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM restaurants r
INNER JOIN orders o ON r.restaurant_id = o.restaurant_id
WHERE YEAR(o.order_date) = YEAR(CURDATE())
  AND MONTH(o.order_date) = MONTH(CURDATE())
GROUP BY r.restaurant_id, r.name
HAVING COUNT(o.order_id) > 20
ORDER BY total_revenue DESC;
```

---

### Section A — Scenario 4: INNER JOIN vs. LEFT JOIN for Order History

**Analysis & Design Justification:** When displaying complete customer order history where some orders reference restaurants that have since been removed from the restaurants table, the choice of join determines whether historical orders are preserved or silently dropped:

- **INNER JOIN Behavior:** Returns only rows where orders.restaurant_id matches an existing restaurants.restaurant_id. Any order referencing a deleted or missing restaurant has no match and is completely excluded from the result set.
- **LEFT JOIN Behavior:** Treats orders as the preserved left table and returns every row from orders. When a matching restaurant exists, its name is populated; when no match exists in restaurants, the order row is still returned with NULL in the restaurant name column (which can be formatted via COALESCE(r.name, 'Restaurant Unavailable')).
- **Recommended Choice:** Use LEFT JOIN (orders LEFT JOIN restaurants) because financial and customer order history pages must never hide valid past transactions simply because a partner restaurant left the platform.

**Impact / Integrity Risk:** Choosing INNER JOIN would cause valid historical orders to vanish from customer receipts and accounting reports whenever a restaurant record is archived or deleted.

```sql
SELECT
    o.order_id,
    COALESCE(r.name, 'Closed / Removed Restaurant') AS restaurant_name,
    o.total_amount
FROM orders o
LEFT JOIN restaurants r ON o.restaurant_id = r.restaurant_id
ORDER BY o.order_id DESC;
```

---

### Section A — Scenario 5: Database VIEWs — Benefits & Front-End Limitations

**Analysis & Design Justification:** Exposing a virtual table via CREATE VIEW top_restaurants provides an abstraction and security layer between the underlying normalized schema and the front-end team:

- **Why a VIEW is Preferred Over Direct Table Access:** (1) Security & Data Masking: Sensitive or internal columns (primary keys, commission rates, owner contact details) remain hidden from front-end queries; (2) Query Simplification & Consistency: Complex multi-table joins and aggregation logic (COUNT, AVG) are centralized in the database, preventing front-end developers from writing inconsistent or inefficient queries.
- **Limitation 1 — Non-Updatable / Read-Only Restrictions:** Because top_restaurants uses aggregate functions (COUNT, AVG), GROUP BY, and joins, it is not updatable—front-end services cannot execute INSERT, UPDATE, or DELETE statements against this VIEW.
- **Limitation 2 — Performance Overhead on Large Datasets:** A standard MySQL VIEW does not store precomputed data (it is not materialized); every SELECT against top_restaurants re-executes the underlying join and aggregation query on the base tables, which can slow down under heavy traffic unless indexed properly or cached.

**Impact / Integrity Risk:** Front-end developers should treat top_restaurants strictly as a read-only analytics endpoint and apply pagination/caching at the API layer.

```sql
CREATE OR REPLACE VIEW top_restaurants AS
SELECT
    r.name AS restaurant_name,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(r.rating), 2) AS average_rating
FROM restaurants r
LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name;
```

---

### Section A — Scenario 6: ACID Transactions (COMMIT, ROLLBACK, and SAVEPOINT)

**Analysis & Design Justification:** The inconsistency occurs because the wallet deduction and payment insertion were executed as separate auto-committed statements rather than inside an atomic database transaction:

- **Mechanism Required:** Database Transaction Control (TCL) enforcing Atomicity (the 'A' in ACID)—guaranteeing that multi-step operations execute as a single indivisible unit of work.
- **COMMIT:** Permanently saves all changes made within the current transaction to the database once both the wallet balance deduction and the payment record insertion succeed.
- **ROLLBACK:** Reverts all uncommitted changes back to the exact state prior to START TRANSACTION if any step fails (e.g., payment insert error or insufficient balance), preventing partial updates and lost customer funds.
- **SAVEPOINT:** Creates an intermediate checkpoint inside a larger transaction (e.g., SAVEPOINT after_wallet_deduct;), allowing the application to roll back partially to that checkpoint (ROLLBACK TO SAVEPOINT) to retry a failed step without aborting earlier valid work in the same transaction.

**Impact / Integrity Risk:** Wrapping both operations inside START TRANSACTION ... COMMIT with a SQLEXCEPTION handler calling ROLLBACK eliminates race conditions and partial wallet deductions.

```sql
START TRANSACTION;

UPDATE customer_wallets
SET balance = balance - 450.00
WHERE customer_id = 101 AND balance >= 450.00;

SAVEPOINT wallet_debited;

INSERT INTO payments (order_id, customer_id, amount, status)
VALUES (5001, 101, 450.00, 'Completed');

-- If both statements succeed:
COMMIT;
-- If payment insert fails, an exception handler executes ROLLBACK;
```

---

