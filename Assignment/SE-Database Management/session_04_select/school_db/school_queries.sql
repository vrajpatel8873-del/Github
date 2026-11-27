-- Session 4: Data Retrieval with SELECT
-- Needs school_setup.sql and school_data.sql to have been run first.
USE school_db;

-- Task 1: four SELECT queries (column aliases used in several)
-- 1a. Students of class 10A sorted by name
SELECT roll_no, name AS student_name, class
FROM students
WHERE class = '10A'
ORDER BY name;

-- 1b. Marks of 80 or more, highest first
SELECT marks_id, roll_no, subject_id, marks_obtained AS marks
FROM marks
WHERE marks_obtained >= 80
ORDER BY marks_obtained DESC;

-- 1c. Three highest marks
SELECT marks_id, roll_no, subject_id, marks_obtained AS marks
FROM marks
ORDER BY marks_obtained DESC
LIMIT 3;

-- 1d. All student names with the column shown as student_name
SELECT name AS student_name FROM students;

-- Task 2: SUM, AVG, COUNT with readable aliases (no subqueries)
SELECT SUM(marks_obtained) AS total_marks_roll_1
FROM marks
WHERE roll_no = 1;

SELECT ROUND(AVG(marks_obtained), 2) AS avg_marks_subject_1
FROM marks
WHERE subject_id = 1;

SELECT COUNT(*) AS students_in_10A
FROM students
WHERE class = '10A';

-- Task 3: grouped queries
SELECT subject_id, ROUND(AVG(marks_obtained), 2) AS avg_marks
FROM marks
GROUP BY subject_id;

SELECT roll_no, SUM(marks_obtained) AS total_marks
FROM marks
GROUP BY roll_no
ORDER BY total_marks DESC;

SELECT subject_id, COUNT(*) AS marks_rows
FROM marks
GROUP BY subject_id;

-- Task 4: topper - roll number with the highest total marks (no subqueries)
SELECT roll_no, SUM(marks_obtained) AS total
FROM marks
GROUP BY roll_no
ORDER BY total DESC
LIMIT 1;
