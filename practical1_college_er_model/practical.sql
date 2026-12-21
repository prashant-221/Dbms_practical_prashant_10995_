-- ======================================================================
-- Step 1 - Create the database and tables (DDL with PK / FK constraints)
-- ======================================================================
DROP DATABASE IF EXISTS college_db;
CREATE DATABASE college_db CHARACTER SET utf8mb4;
USE college_db;

CREATE TABLE department (
    dept_id    INT          PRIMARY KEY AUTO_INCREMENT,
    dept_name  VARCHAR(60)  NOT NULL UNIQUE,
    building   VARCHAR(40)
) ENGINE=InnoDB;

CREATE TABLE faculty (
    faculty_id    INT          PRIMARY KEY AUTO_INCREMENT,
    faculty_name  VARCHAR(80)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    designation   VARCHAR(40)  NOT NULL,
    dept_id       INT          NOT NULL,
    CONSTRAINT fk_faculty_dept FOREIGN KEY (dept_id)
        REFERENCES department(dept_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE student (
    student_id      INT          PRIMARY KEY AUTO_INCREMENT,
    student_name    VARCHAR(80)  NOT NULL,
    dob             DATE         NOT NULL,
    gender          ENUM('M','F','O') NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    phone           CHAR(10),
    admission_year  YEAR         NOT NULL,
    dept_id         INT          NOT NULL,
    CONSTRAINT fk_student_dept FOREIGN KEY (dept_id)
        REFERENCES department(dept_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=1001;

CREATE TABLE course (
    course_id    VARCHAR(10)  PRIMARY KEY,
    course_name  VARCHAR(100) NOT NULL,
    credits      TINYINT      NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id      INT          NOT NULL,
    faculty_id   INT          NOT NULL,
    CONSTRAINT fk_course_dept FOREIGN KEY (dept_id)
        REFERENCES department(dept_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_course_faculty FOREIGN KEY (faculty_id)
        REFERENCES faculty(faculty_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE enrollment (
    enrollment_id  INT         PRIMARY KEY AUTO_INCREMENT,
    student_id     INT         NOT NULL,
    course_id      VARCHAR(10) NOT NULL,
    enroll_date    DATE        NOT NULL,
    grade          CHAR(2),
    CONSTRAINT uq_student_course UNIQUE (student_id, course_id),
    CONSTRAINT fk_enr_student FOREIGN KEY (student_id)
        REFERENCES student(student_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_enr_course FOREIGN KEY (course_id)
        REFERENCES course(course_id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

SHOW TABLES;

-- ======================================================================
-- Step 2 - Insert sample data (DML)
-- ======================================================================
USE college_db;
INSERT INTO department (dept_id, dept_name, building) VALUES
 (1,'Computer Science & Engineering','Block A'),
 (2,'Information Technology','Block B'),
 (3,'Electronics & Communication','Block C');

INSERT INTO faculty (faculty_id, faculty_name, email, designation, dept_id) VALUES
 (501,'Dr. Meena Kapoor','meena.kapoor@college.edu','Professor',1),
 (502,'Prof. Sanjay Rao','sanjay.rao@college.edu','Associate Professor',1),
 (503,'Dr. Neha Bansal','neha.bansal@college.edu','Assistant Professor',2),
 (504,'Prof. Rajesh Menon','rajesh.menon@college.edu','Associate Professor',2),
 (505,'Dr. Alok Tiwari','alok.tiwari@college.edu','Professor',3);

INSERT INTO student (student_id, student_name, dob, gender, email, phone, admission_year, dept_id) VALUES
 (1001,'Aarav Sharma','2005-03-14','M','aarav.sharma@college.edu','9876500001',2024,1),
 (1002,'Diya Patel','2005-07-22','F','diya.patel@college.edu','9876500002',2024,1),
 (1003,'Rohan Verma','2004-11-05','M','rohan.verma@college.edu','9876500003',2024,2),
 (1004,'Sneha Joshi','2005-01-30','F','sneha.joshi@college.edu','9876500004',2024,2),
 (1005,'Kabir Singh','2005-09-18','M','kabir.singh@college.edu','9876500005',2024,3),
 (1006,'Ananya Gupta','2005-05-09','F','ananya.gupta@college.edu','9876500006',2024,1),
 (1007,'Vivaan Mehta','2004-12-25','M','vivaan.mehta@college.edu','9876500007',2024,3),
 (1008,'Isha Reddy','2005-02-11','F','isha.reddy@college.edu','9876500008',2024,2);

INSERT INTO course (course_id, course_name, credits, dept_id, faculty_id) VALUES
 ('CS201','Database Management Systems',4,1,501),
 ('CS202','Data Structures',4,1,502),
 ('MA201','Discrete Mathematics',3,1,502),
 ('IT201','Web Technologies',3,2,503),
 ('IT202','Computer Networks',3,2,504),
 ('EC201','Digital Electronics',4,3,505);

INSERT INTO enrollment (student_id, course_id, enroll_date, grade) VALUES
 (1001,'CS201','2025-07-15','A'),  (1001,'CS202','2025-07-15','A+'),
 (1002,'CS201','2025-07-15','B+'), (1002,'MA201','2025-07-16','A'),
 (1003,'IT201','2025-07-16','A'),  (1003,'IT202','2025-07-16','B'),
 (1004,'IT201','2025-07-17','A+'), (1004,'CS201','2025-07-17','B'),
 (1005,'EC201','2025-07-17','A'),  (1006,'CS202','2025-07-18','A'),
 (1006,'CS201','2025-07-18','A+'), (1007,'EC201','2025-07-18','B+'),
 (1008,'IT202','2025-07-19','A'),  (1008,'IT201','2025-07-19','B+');

SELECT 'department' AS tbl, COUNT(*) AS `rows` FROM department
UNION ALL SELECT 'faculty', COUNT(*) FROM faculty
UNION ALL SELECT 'student', COUNT(*) FROM student
UNION ALL SELECT 'course', COUNT(*) FROM course
UNION ALL SELECT 'enrollment', COUNT(*) FROM enrollment;

-- ======================================================================
-- Step 3 - Table structures and primary keys (DESCRIBE)
-- ======================================================================
USE college_db;
DESCRIBE department;
DESCRIBE faculty;
DESCRIBE student;
DESCRIBE course;
DESCRIBE enrollment;

-- ======================================================================
-- Step 4 - Listing the foreign-key relationships
-- ======================================================================
SELECT k.TABLE_NAME AS child_table, k.COLUMN_NAME AS fk_column,
       k.REFERENCED_TABLE_NAME AS parent_table, k.REFERENCED_COLUMN_NAME AS pk_column,
       r.UPDATE_RULE, r.DELETE_RULE
FROM information_schema.KEY_COLUMN_USAGE k
JOIN information_schema.REFERENTIAL_CONSTRAINTS r
  ON r.CONSTRAINT_NAME = k.CONSTRAINT_NAME AND r.CONSTRAINT_SCHEMA = k.CONSTRAINT_SCHEMA
WHERE k.TABLE_SCHEMA = 'college_db' AND k.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY k.TABLE_NAME, k.COLUMN_NAME;

-- ======================================================================
-- Step 5 - Proving that the constraints are enforced
-- ======================================================================
USE college_db;
-- 1. Foreign key violation: department 99 does not exist
INSERT INTO student VALUES (1099,'Test User','2005-01-01','M','test@college.edu','9000000000',2024,99);
-- 2. Primary key violation: student 1001 already exists
INSERT INTO student VALUES (1001,'Duplicate','2005-01-01','M','dup@college.edu','9000000001',2024,1);
-- 3. UNIQUE violation: student 1001 is already enrolled in CS201
INSERT INTO enrollment (student_id, course_id, enroll_date) VALUES (1001,'CS201','2025-07-20');
-- 4. Parent row still referenced: cannot delete department 1
DELETE FROM department WHERE dept_id = 1;
-- 5. CHECK violation: credits must be between 1 and 6
INSERT INTO course VALUES ('XX999','Invalid Course',9,1,501);

-- ======================================================================
-- Step 6 - Three-schema architecture demonstrated on this database
-- ======================================================================
USE college_db;
-- EXTERNAL LEVEL : a user view (hides dob, phone, email)
CREATE OR REPLACE VIEW v_student_public AS
SELECT s.student_id, s.student_name, d.dept_name, s.admission_year
FROM student s JOIN department d ON d.dept_id = s.dept_id;
SELECT * FROM v_student_public;

-- CONCEPTUAL LEVEL : logical structure (tables + constraints)
SHOW TABLES;

-- INTERNAL LEVEL : storage engine and physical indexes
SELECT TABLE_NAME, ENGINE, ROW_FORMAT, TABLE_COLLATION FROM information_schema.TABLES
WHERE TABLE_SCHEMA='college_db' AND TABLE_TYPE='BASE TABLE';
SELECT INDEX_NAME, COLUMN_NAME, SEQ_IN_INDEX AS seq, IF(NON_UNIQUE=0,'UNIQUE','NON-UNIQUE') AS kind
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA='college_db' AND TABLE_NAME='enrollment' ORDER BY INDEX_NAME, SEQ_IN_INDEX;

-- ======================================================================
-- Step 7 - A query that uses every relationship
-- ======================================================================
USE college_db;
SELECT s.student_name, c.course_name, f.faculty_name, d.dept_name
FROM enrollment e
JOIN student    s ON s.student_id = e.student_id
JOIN course     c ON c.course_id  = e.course_id
JOIN faculty    f ON f.faculty_id = c.faculty_id
JOIN department d ON d.dept_id    = c.dept_id
ORDER BY s.student_name, c.course_name
LIMIT 10;
