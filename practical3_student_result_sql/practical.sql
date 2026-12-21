-- ======================================================================
-- Step 1 - Create the database and tables (DDL)
-- ======================================================================
DROP DATABASE IF EXISTS result_db;
CREATE DATABASE result_db;
USE result_db;

CREATE TABLE student (
    Student_ID    INT          PRIMARY KEY,
    Student_Name  VARCHAR(80)  NOT NULL,
    Department    VARCHAR(30)  NOT NULL,
    Semester      TINYINT      NOT NULL CHECK (Semester BETWEEN 1 AND 8)
);

CREATE TABLE subject (
    Subject_ID    INT          PRIMARY KEY,
    Subject_Name  VARCHAR(80)  NOT NULL UNIQUE,
    Credits       TINYINT      NOT NULL CHECK (Credits BETWEEN 1 AND 6)
);

CREATE TABLE result (
    Result_ID   INT  PRIMARY KEY AUTO_INCREMENT,
    Student_ID  INT  NOT NULL,
    Subject_ID  INT  NOT NULL,
    Marks       INT  NOT NULL CHECK (Marks BETWEEN 0 AND 100),
    Grade       VARCHAR(2),
    CONSTRAINT uq_student_subject UNIQUE (Student_ID, Subject_ID),
    CONSTRAINT fk_result_student FOREIGN KEY (Student_ID) REFERENCES student(Student_ID)
        ON DELETE CASCADE,
    CONSTRAINT fk_result_subject FOREIGN KEY (Subject_ID) REFERENCES subject(Subject_ID)
        ON DELETE RESTRICT
);

SHOW TABLES;
DESCRIBE result;

-- ======================================================================
-- Step 2 - Insert records (DML)
-- ======================================================================
USE result_db;
INSERT INTO student VALUES
 (1,'Aarav Sharma','CSE',3),
 (2,'Diya Patel','CSE',3),
 (3,'Rohan Verma','IT',3),
 (4,'Sneha Joshi','IT',3),
 (5,'Kabir Singh','ECE',3),
 (6,'Ananya Gupta','CSE',3),
 (7,'Vivaan Mehta','ECE',3),
 (8,'Isha Reddy','IT',3),
 (9,'Arjun Nair','CSE',5),
 (10,'Meera Iyer','ECE',5),
 (11,'Rahul Khanna','IT',5),
 (12,'Priya Das','CSE',5);

INSERT INTO subject VALUES
 (101,'Database Management Systems',4),
 (102,'Data Structures',4),
 (103,'Operating Systems',3),
 (104,'Computer Networks',3),
 (105,'Discrete Mathematics',3);

INSERT INTO result (Student_ID, Subject_ID, Marks) VALUES
 (1,101,66),
 (1,102,93),
 (1,103,73),
 (2,101,92),
 (2,102,97),
 (2,103,87),
 (3,101,67),
 (3,102,66),
 (3,103,70),
 (4,101,92),
 (4,102,75),
 (4,103,50),
 (5,101,49),
 (5,102,89),
 (5,103,70),
 (6,101,68),
 (6,102,78),
 (6,103,77),
 (7,101,88),
 (7,102,49),
 (7,103,35),
 (8,101,66),
 (8,102,57),
 (8,103,47),
 (9,101,43),
 (9,102,72),
 (9,103,89),
 (10,101,94),
 (10,102,82),
 (10,103,78),
 (11,101,40),
 (11,102,76),
 (11,103,63),
 (12,101,66),
 (12,102,79),
 (12,103,85);

-- Assign grades from marks
UPDATE result SET Grade = CASE
    WHEN Marks >= 90 THEN 'O'
    WHEN Marks >= 80 THEN 'A+'
    WHEN Marks >= 70 THEN 'A'
    WHEN Marks >= 60 THEN 'B+'
    WHEN Marks >= 50 THEN 'B'
    WHEN Marks >= 40 THEN 'C'
    ELSE 'F' END;

SELECT (SELECT COUNT(*) FROM student) AS students,
       (SELECT COUNT(*) FROM subject) AS subjects,
       (SELECT COUNT(*) FROM result)  AS results;

-- ======================================================================
-- Step 3 - Constraints being enforced
-- ======================================================================
USE result_db;
INSERT INTO student VALUES (1,'Duplicate Id','CSE',3);                 -- PRIMARY KEY
INSERT INTO result (Student_ID,Subject_ID,Marks) VALUES (99,101,70);   -- FOREIGN KEY
INSERT INTO subject VALUES (106,'Data Structures',4);                  -- UNIQUE
INSERT INTO student VALUES (13,NULL,'CSE',3);                          -- NOT NULL
INSERT INTO result (Student_ID,Subject_ID,Marks) VALUES (1,104,150);   -- CHECK

-- ======================================================================
-- Step 4 - Retrieving records with SELECT
-- ======================================================================
USE result_db;
SELECT * FROM student;
SELECT Student_Name, Department FROM student WHERE Department = 'CSE';
SELECT * FROM student WHERE Student_Name LIKE 'A%';
SELECT * FROM student WHERE Department IN ('IT','ECE') AND Semester = 3;
SELECT DISTINCT Department FROM student;
SELECT * FROM result WHERE Marks BETWEEN 80 AND 100 LIMIT 5;

-- ======================================================================
-- Step 5 - UPDATE and DELETE
-- ======================================================================
USE result_db;
SELECT * FROM result WHERE Result_ID = 5;
UPDATE result SET Marks = 85 WHERE Result_ID = 5;
UPDATE result SET Grade = 'A+' WHERE Result_ID = 5;
SELECT * FROM result WHERE Result_ID = 5;

INSERT INTO student VALUES (13,'Temp Student','CSE',3);
INSERT INTO result (Student_ID,Subject_ID,Marks,Grade) VALUES (13,101,55,'B');
SELECT COUNT(*) AS students_before FROM student;
DELETE FROM student WHERE Student_ID = 13;      -- child result row is removed by ON DELETE CASCADE
SELECT COUNT(*) AS students_after FROM student;
SELECT COUNT(*) AS orphan_results FROM result WHERE Student_ID = 13;

-- ======================================================================
-- Step 6 - Aggregate functions
-- ======================================================================
USE result_db;
SELECT COUNT(*)  AS total_results,
       SUM(Marks) AS total_marks,
       ROUND(AVG(Marks),2) AS average_marks,
       MAX(Marks) AS highest,
       MIN(Marks) AS lowest
FROM result;

SELECT COUNT(DISTINCT Student_ID) AS students_with_results FROM result;
SELECT SUM(Marks) AS aarav_total, AVG(Marks) AS aarav_avg FROM result WHERE Student_ID = 1;

-- ======================================================================
-- Step 7 - GROUP BY, HAVING and ORDER BY
-- ======================================================================
USE result_db;
-- Average marks of each subject, best first
SELECT Subject_ID, COUNT(*) AS appeared, ROUND(AVG(Marks),2) AS avg_marks
FROM result GROUP BY Subject_ID ORDER BY avg_marks DESC;

-- Students whose average is above 75 (HAVING filters groups)
SELECT Student_ID, SUM(Marks) AS total, ROUND(AVG(Marks),2) AS average
FROM result GROUP BY Student_ID HAVING AVG(Marks) > 75
ORDER BY average DESC;

-- Department-wise student count
SELECT Department, COUNT(*) AS students FROM student
GROUP BY Department ORDER BY students DESC, Department;

-- ======================================================================
-- Step 8 - VIEW for student result details
-- ======================================================================
USE result_db;
CREATE OR REPLACE VIEW v_student_result AS
SELECT s.Student_ID, s.Student_Name, s.Department, sb.Subject_Name,
       r.Marks, r.Grade,
       IF(r.Grade = 'F', 'FAIL', 'PASS') AS Status
FROM result r
JOIN student s  ON s.Student_ID  = r.Student_ID
JOIN subject sb ON sb.Subject_ID = r.Subject_ID;

SELECT * FROM v_student_result WHERE Student_ID IN (1,2) ORDER BY Student_ID, Subject_Name;
SELECT * FROM v_student_result WHERE Status = 'FAIL';

-- ======================================================================
-- Step 9 - INDEX on Student_ID
-- ======================================================================
USE result_db;
CREATE INDEX idx_result_student ON result (Student_ID);
SELECT INDEX_NAME, COLUMN_NAME, SEQ_IN_INDEX AS seq, IF(NON_UNIQUE=0,'UNIQUE','NON-UNIQUE') AS kind
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA='result_db' AND TABLE_NAME='result' ORDER BY INDEX_NAME, SEQ_IN_INDEX;
EXPLAIN SELECT * FROM result WHERE Student_ID = 3\G

-- ======================================================================
-- Step 10 - JOIN and nested (sub) queries
-- ======================================================================
USE result_db;
-- INNER JOIN: marks with student and subject names
SELECT s.Student_Name, sb.Subject_Name, r.Marks, r.Grade
FROM result r JOIN student s ON s.Student_ID = r.Student_ID
              JOIN subject sb ON sb.Subject_ID = r.Subject_ID
WHERE s.Student_ID = 1;

-- LEFT JOIN: subjects nobody has a result for
SELECT sb.Subject_Name, COUNT(r.Result_ID) AS results
FROM subject sb LEFT JOIN result r ON r.Subject_ID = sb.Subject_ID
GROUP BY sb.Subject_ID, sb.Subject_Name;

-- Nested (scalar) : students scoring more than the overall average
SELECT Student_ID, Subject_ID, Marks FROM result
WHERE Marks > (SELECT AVG(Marks) FROM result) ORDER BY Marks DESC LIMIT 5;

-- Nested (IN) : students who failed at least one subject
SELECT Student_Name FROM student
WHERE Student_ID IN (SELECT Student_ID FROM result WHERE Grade = 'F');

-- Correlated : topper of every subject
SELECT r.Subject_ID, s.Student_Name, r.Marks
FROM result r JOIN student s ON s.Student_ID = r.Student_ID
WHERE r.Marks = (SELECT MAX(Marks) FROM result WHERE Subject_ID = r.Subject_ID)
ORDER BY r.Subject_ID;

-- ======================================================================
-- Step 11a - DCL: CREATE USER, GRANT and REVOKE
-- ======================================================================
DROP USER IF EXISTS 'result_viewer'@'localhost';
DROP USER IF EXISTS 'result_editor'@'localhost';
CREATE USER 'result_viewer'@'localhost' IDENTIFIED BY 'View@123';
CREATE USER 'result_editor'@'localhost' IDENTIFIED BY 'Edit@123';

GRANT SELECT ON result_db.* TO 'result_viewer'@'localhost';
GRANT SELECT, INSERT, UPDATE ON result_db.result TO 'result_editor'@'localhost';
SHOW GRANTS FOR 'result_editor'@'localhost';

REVOKE INSERT ON result_db.result FROM 'result_editor'@'localhost';
SHOW GRANTS FOR 'result_editor'@'localhost';

-- ======================================================================
-- Step 11c - TCL: START TRANSACTION, SAVEPOINT, ROLLBACK and COMMIT
-- ======================================================================
USE result_db;
SELECT Result_ID, Marks FROM result WHERE Result_ID IN (1,2,3);

START TRANSACTION;
UPDATE result SET Marks = Marks + 5 WHERE Result_ID = 1;
SAVEPOINT after_first_update;
UPDATE result SET Marks = Marks + 5 WHERE Result_ID = 2;
SELECT Result_ID, Marks FROM result WHERE Result_ID IN (1,2,3);   -- both updated

ROLLBACK TO SAVEPOINT after_first_update;                           -- undo only the 2nd update
SELECT Result_ID, Marks FROM result WHERE Result_ID IN (1,2,3);

COMMIT;                                                             -- make the 1st update permanent
SELECT Result_ID, Marks FROM result WHERE Result_ID IN (1,2,3);

START TRANSACTION;
DELETE FROM result WHERE Result_ID = 3;
ROLLBACK;                                                           -- delete is cancelled
SELECT Result_ID, Marks FROM result WHERE Result_ID IN (1,2,3);

UPDATE result SET Marks = 66 WHERE Result_ID = 1;                   -- restore the original value
