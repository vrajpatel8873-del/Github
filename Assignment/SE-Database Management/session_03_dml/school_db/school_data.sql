-- Session 3: DML Operations
-- Run school_setup.sql first (it rebuilds school_db from scratch).
USE school_db;

-- Task 1: 8 students and 5 subjects - exactly two INSERT statements for these 13 rows
INSERT INTO students (roll_no, name, class, city, email) VALUES
    (1, 'Riya Shah',    '9A', 'Ahmedabad',  'riya.shah@example.com'),
    (2, 'Arjun Mehta',  '9A', 'Surat',      'arjun.mehta@example.com'),
    (3, 'Priya Patel',  '9A', 'Rajkot',     'priya.patel@example.com'),
    (4, 'Kabir Joshi',  '9A', 'Ahmedabad',  'kabir.joshi@example.com'),
    (5, 'Sneha Desai',  '9B', 'Vadodara',   'sneha.desai@example.com'),
    (6, 'Dev Trivedi',  '9B', 'Gandhinagar','dev.trivedi@example.com'),
    (7, 'Isha Bhatt',   '9B', 'Bhavnagar',  'isha.bhatt@example.com'),
    (8, 'Manav Parikh', '9B', 'Jamnagar',   'manav.parikh@example.com');

INSERT INTO subjects (subject_id, subject_name, max_marks) VALUES
    (1, 'Maths',          100),
    (2, 'Science',        100),
    (3, 'English',        100),
    (4, 'Hindi',          100),
    (5, 'Social Science', 100);

SELECT * FROM students;
SELECT * FROM subjects;

-- Task 2: 20 marks rows - students 1 to 5 x subjects 1 to 4 (subject 5 gets no marks).
-- marks_id is left out of the column list so AUTO_INCREMENT fills it.
INSERT INTO marks (roll_no, subject_id, marks_obtained) VALUES
    (1, 1, 78), (1, 2, 85), (1, 3, 92), (1, 4, 64),
    (2, 1, 55), (2, 2, 48), (2, 3, 67), (2, 4, 72),
    (3, 1, 88), (3, 2, 91), (3, 3, 76), (3, 4, 95),
    (4, 1, 42), (4, 2, 58), (4, 3, 35), (4, 4, 61),
    (5, 1, 70), (5, 2, 83), (5, 3, 98), (5, 4, 66);

-- Task 3: UPDATEs, each with a WHERE clause and each followed by a SELECT.
-- Safe Updates (Error 1175) refuses a WHERE on a non-key column, so switch it off for this one.
SET SQL_SAFE_UPDATES = 0;
UPDATE students SET class = '10A' WHERE class = '9A';
SET SQL_SAFE_UPDATES = 1;
SELECT * FROM students;

-- WHERE on the primary key, so Safe Updates stays on
UPDATE students SET city = 'Gandhinagar' WHERE roll_no = 3;
SELECT * FROM students WHERE roll_no = 3;

UPDATE marks SET marks_obtained = marks_obtained + 5 WHERE marks_id = 2;
SELECT * FROM marks WHERE marks_id = 2;

-- Task 4: add a duplicate marks row on purpose, then remove it with DELETE ... LIMIT 1
SELECT * FROM marks LIMIT 5;          -- first five rows BEFORE

INSERT INTO marks (roll_no, subject_id, marks_obtained) VALUES (4, 4, 61);
SET @dup_id = LAST_INSERT_ID();
DELETE FROM marks WHERE marks_id = @dup_id LIMIT 1;

-- Delete student 5's marks first, then the student, so no marks row points at a missing roll number
SET SQL_SAFE_UPDATES = 0;
DELETE FROM marks WHERE roll_no = 5;
SET SQL_SAFE_UPDATES = 1;
DELETE FROM students WHERE roll_no = 5;

SELECT * FROM marks LIMIT 5;          -- first five rows AFTER
