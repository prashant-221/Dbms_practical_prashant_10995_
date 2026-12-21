-- ======================================================================
-- Step 1 - Create the relations with integrity constraints
-- ======================================================================
DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db;
USE library_db;

CREATE TABLE student (
    Student_ID    INT          PRIMARY KEY,
    Student_Name  VARCHAR(80)  NOT NULL,
    Department    VARCHAR(50)  NOT NULL
);

CREATE TABLE book (
    Book_ID    INT           PRIMARY KEY,
    Book_Name  VARCHAR(120)  NOT NULL,
    Author     VARCHAR(80)   NOT NULL,
    Price      DECIMAL(8,2)  NOT NULL CHECK (Price > 0)
);

CREATE TABLE issue (
    Issue_ID    INT   PRIMARY KEY AUTO_INCREMENT,
    Student_ID  INT   NOT NULL,
    Book_ID     INT   NOT NULL,
    Issue_Date  DATE  NOT NULL,
    CONSTRAINT uq_issue_candidate UNIQUE (Student_ID, Book_ID, Issue_Date),
    CONSTRAINT fk_issue_student FOREIGN KEY (Student_ID) REFERENCES student(Student_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_issue_book FOREIGN KEY (Book_ID) REFERENCES book(Book_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

SHOW TABLES;

-- ======================================================================
-- Step 2 - Insert sample data
-- ======================================================================
USE library_db;
INSERT INTO student VALUES
 (1,'Aarav Sharma','CSE'), (2,'Diya Patel','CSE'), (3,'Rohan Verma','IT'),
 (4,'Sneha Joshi','IT'),   (5,'Kabir Singh','ECE'),(6,'Ananya Gupta','CSE'),
 (7,'Vivaan Mehta','ECE');

INSERT INTO book VALUES
 (101,'Database System Concepts','Silberschatz, Korth',799.00),
 (102,'Fundamentals of Database Systems','Elmasri, Navathe',699.00),
 (103,'The C Programming Language','Kernighan, Ritchie',350.00),
 (104,'Operating System Concepts','Silberschatz, Galvin',749.00),
 (105,'Computer Networks','Andrew Tanenbaum',650.00),
 (106,'Let Us C','Yashavant Kanetkar',450.00),
 (107,'Digital Design','Morris Mano',480.00),
 (108,'Data Structures Using C','Reema Thareja',520.00);

INSERT INTO issue (Student_ID, Book_ID, Issue_Date) VALUES
 (1,101,'2026-01-05'), (1,103,'2026-01-12'), (2,101,'2026-01-06'),
 (3,105,'2026-01-08'), (3,102,'2026-01-15'), (4,104,'2026-01-10'),
 (6,101,'2026-01-18'), (6,108,'2026-01-20'), (5,107,'2026-01-11'),
 (2,106,'2026-01-22');

SELECT (SELECT COUNT(*) FROM student) AS students,
       (SELECT COUNT(*) FROM book)    AS books,
       (SELECT COUNT(*) FROM issue)   AS issues;

-- ======================================================================
-- Step 3 - Keys identified in the implemented schema
-- ======================================================================
SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA='library_db' AND CONSTRAINT_TYPE IN ('PRIMARY KEY','UNIQUE','FOREIGN KEY')
ORDER BY TABLE_NAME, FIELD(CONSTRAINT_TYPE,'PRIMARY KEY','UNIQUE','FOREIGN KEY');

-- ======================================================================
-- Step 4 - Relational algebra expressions executed as SQL
-- ======================================================================
USE library_db;
-- (a) Display all students                         :  STUDENT
SELECT * FROM student;

-- (b) Students who have issued books               :  pi Student_ID, Student_Name, Department (STUDENT |x| ISSUE)
SELECT DISTINCT s.Student_ID, s.Student_Name, s.Department
FROM student s NATURAL JOIN issue i;

-- (c) Books costing more than Rs. 500              :  sigma Price>500 (BOOK)
SELECT * FROM book WHERE Price > 500;

-- (d) Students who have issued a particular book   :  pi Student_Name (sigma Book_Name='Database System Concepts' (STUDENT |x| ISSUE |x| BOOK))
SELECT DISTINCT s.Student_Name
FROM student s JOIN issue i ON s.Student_ID = i.Student_ID
               JOIN book  b ON b.Book_ID    = i.Book_ID
WHERE b.Book_Name = 'Database System Concepts';

-- ======================================================================
-- Step 5 - Selection, Projection and Join demonstrated one at a time
-- ======================================================================
USE library_db;
-- SELECTION (sigma): chooses ROWS that satisfy a condition
SELECT * FROM student WHERE Department = 'CSE';

-- PROJECTION (pi): chooses COLUMNS (duplicates removed)
SELECT DISTINCT Department FROM student;

-- JOIN (|x|): combines rows of two relations on matching values
SELECT i.Issue_ID, s.Student_Name, i.Book_ID, i.Issue_Date
FROM issue i JOIN student s ON s.Student_ID = i.Student_ID
WHERE i.Issue_ID <= 4;

-- All three together: names of CSE students and the books they issued
SELECT s.Student_Name, b.Book_Name
FROM student s JOIN issue i ON s.Student_ID = i.Student_ID
               JOIN book b  ON b.Book_ID = i.Book_ID
WHERE s.Department = 'CSE'
ORDER BY s.Student_Name;

-- ======================================================================
-- Step 6 - Integrity constraints in action
-- ======================================================================
USE library_db;
INSERT INTO issue (Student_ID, Book_ID, Issue_Date) VALUES (99, 101, '2026-02-01');
DELETE FROM book WHERE Book_ID = 101;
INSERT INTO book VALUES (109, 'Free Book', 'Nobody', -10);
INSERT INTO issue (Student_ID, Book_ID, Issue_Date) VALUES (1, 101, '2026-01-05');
