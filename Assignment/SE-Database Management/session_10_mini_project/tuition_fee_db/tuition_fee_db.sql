DROP DATABASE IF EXISTS tuition_fee_db;

-- Mini Project 3: Tuition Fee DB

-- ===== Task 1: schema =====
CREATE DATABASE tuition_fee_db;
USE tuition_fee_db;

-- parent tables first, payments last
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL,
    class      VARCHAR(10) NOT NULL,
    city       VARCHAR(30)
);

CREATE TABLE courses (
    course_id    INT PRIMARY KEY,
    course_name  VARCHAR(50) NOT NULL,
    monthly_fee  DECIMAL(8,2) NOT NULL
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id  INT NOT NULL,
    amount     DECIMAL(8,2) NOT NULL,
    paid_on    DATE NOT NULL,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id)  REFERENCES courses(course_id)
);

-- ===== Task 2: CRUD =====
-- students and courses before payments, or the foreign keys refuse the payment rows
INSERT INTO students (student_id, name, class, city) VALUES
    (1, 'Riya Shah',   '10A', 'Ahmedabad'),
    (2, 'Arjun Mehta', '10A', 'Surat'),
    (3, 'Priya Patel', '10B', 'Rajkot'),
    (4, 'Kabir Joshi', '9A',  'Ahmedabad'),
    (5, 'Sneha Desai', '9A',  'Vadodara');

INSERT INTO courses (course_id, course_name, monthly_fee) VALUES
    (1, 'Spoken English', 800.00),
    (2, 'Mathematics',   1500.00),
    (3, 'Coding Basics', 2500.00);

-- 10 payments in two different months (October and November 2026)
INSERT INTO payments (student_id, course_id, amount, paid_on) VALUES
    (1, 1,  800.00, '2026-10-03'),   -- payment 1
    (2, 2, 1500.00, '2026-10-05'),   -- payment 2
    (3, 3, 2500.00, '2026-10-07'),   -- payment 3
    (4, 1,  800.00, '2026-10-10'),   -- payment 4
    (5, 2, 1500.00, '2026-10-12'),   -- payment 5 (deleted below)
    (1, 1,  800.00, '2026-11-03'),   -- payment 6
    (2, 2, 1500.00, '2026-11-04'),   -- payment 7
    (3, 3, 2500.00, '2026-11-06'),   -- payment 8
    (4, 3, 2500.00, '2026-11-09'),   -- payment 9
    (5, 1,  800.00, '2026-11-11');   -- payment 10

-- UPDATE one course's fee and DELETE one payment (both with a WHERE clause)
UPDATE courses  SET monthly_fee = 1800.00 WHERE course_id = 2;
DELETE FROM payments WHERE payment_id = 5;

-- JOIN: student name, course name, amount and date, sorted by date
SELECT s.name AS student, c.course_name, p.amount, p.paid_on
FROM payments p
JOIN students s ON s.student_id = p.student_id
JOIN courses  c ON c.course_id  = p.course_id
ORDER BY p.paid_on;

-- ===== Task 3: monthly_fee_summary =====
DROP PROCEDURE IF EXISTS monthly_fee_summary;

DELIMITER $$
CREATE PROCEDURE monthly_fee_summary(IN p_month INT, IN p_year INT)
BEGIN
    -- each course with its number of payments and total collected for the month
    SELECT c.course_name,
           COUNT(p.payment_id) AS num_payments,
           SUM(p.amount)       AS total_collected
    FROM payments p
    JOIN courses c ON c.course_id = p.course_id
    WHERE MONTH(p.paid_on) = p_month AND YEAR(p.paid_on) = p_year
    GROUP BY c.course_id, c.course_name
    ORDER BY c.course_name;

    -- the grand total, in its own SELECT
    SELECT COALESCE(SUM(amount), 0) AS grand_total
    FROM payments
    WHERE MONTH(paid_on) = p_month AND YEAR(paid_on) = p_year;
END$$
DELIMITER ;

-- ===== Task 4: call it for both months and check against hand addition =====
-- Hand addition of the 10 payments (payment 5 was deleted above, so it is not in the totals):
--   October 2026: 800 + 1500 + 2500 + 800 + 1500 = 7100, minus deleted payment 5 (1500) = 5600
--       Spoken English: 800 + 800            = 1600  (2 payments)
--       Mathematics:    1500 (payment 2 only)  = 1500  (1 payment)
--       Coding Basics:  2500                 = 2500  (1 payment)
--       grand total 1600 + 1500 + 2500       = 5600
--   November 2026: 800 + 1500 + 2500 + 2500 + 800 = 8100
--       Spoken English: 800 + 800            = 1600  (2 payments)
--       Mathematics:    1500                 = 1500  (1 payment)
--       Coding Basics:  2500 + 2500          = 5000  (2 payments)
--       grand total 1600 + 1500 + 5000       = 8100
CALL monthly_fee_summary(10, 2026);   -- screenshot: summary_month1.png
CALL monthly_fee_summary(11, 2026);   -- screenshot: summary_month2.png
