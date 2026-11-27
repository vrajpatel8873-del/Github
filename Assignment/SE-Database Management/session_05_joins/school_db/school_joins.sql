-- Session 5: Joins and Relationships
-- Needs school_setup.sql and school_data.sql to have been run first.
-- Re-running this file: the two ALTER TABLE statements fail with "Duplicate key name" if the
-- keys already exist - rebuild with school_setup.sql + school_data.sql for a clean run.
USE school_db;

-- Task 1: foreign keys with ALTER TABLE
ALTER TABLE marks
    ADD CONSTRAINT fk_marks_student FOREIGN KEY (roll_no) REFERENCES students(roll_no);

ALTER TABLE marks
    ADD CONSTRAINT fk_marks_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id);

-- Try to insert a marks row for roll number 99 (no such student). It is left commented out so the
-- script can run top to bottom; uncomment it to see the key working. The error it gives:
--
--   INSERT INTO marks (roll_no, subject_id, marks_obtained) VALUES (99, 1, 50);
--
--   Error Code: 1452. Cannot add or update a child row: a foreign key constraint fails
--   (`school_db`.`marks`, CONSTRAINT `fk_marks_student` FOREIGN KEY (`roll_no`)
--   REFERENCES `students` (`roll_no`))

-- Task 2: report card of roll number 1 (INNER JOIN, aliases s, m, sub, JOIN ... ON)
SELECT s.name, sub.subject_name, m.marks_obtained, sub.max_marks
FROM students s
JOIN marks m     ON m.roll_no = s.roll_no
JOIN subjects sub ON sub.subject_id = m.subject_id
WHERE s.roll_no = 1
ORDER BY sub.subject_name;

-- Task 3: a new student with no marks, then LEFT JOIN to list students with no marks
INSERT INTO students (roll_no, name, class, city, email)
VALUES (9, 'Neel Vora', '9B', 'Surat', 'neel.vora@example.com');

SELECT s.roll_no, s.name, s.class
FROM students s
LEFT JOIN marks m ON m.roll_no = s.roll_no
WHERE m.marks_id IS NULL;

-- Task 4: RIGHT JOIN - every subject with how many marks are recorded (subject 5 shows 0)
SELECT sub.subject_id, sub.subject_name, COUNT(m.marks_id) AS marks_recorded
FROM marks m
RIGHT JOIN subjects sub ON sub.subject_id = m.subject_id
GROUP BY sub.subject_id, sub.subject_name
ORDER BY sub.subject_id;
