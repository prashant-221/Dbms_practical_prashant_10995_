-- ======================================================================
-- Part A, Step 1 - Create the database and tables
-- ======================================================================
DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE patient (
    Patient_ID    INT          PRIMARY KEY AUTO_INCREMENT,
    Patient_Name  VARCHAR(80)  NOT NULL,
    Age           INT          NOT NULL CHECK (Age BETWEEN 0 AND 120),
    Gender        ENUM('Male','Female','Other') NOT NULL
) AUTO_INCREMENT = 1;

CREATE TABLE doctor (
    Doctor_ID       INT          PRIMARY KEY AUTO_INCREMENT,
    Doctor_Name     VARCHAR(80)  NOT NULL,
    Specialization  VARCHAR(60)  NOT NULL
);

CREATE TABLE appointment (
    Appointment_ID    INT       PRIMARY KEY AUTO_INCREMENT,
    Patient_ID        INT       NOT NULL,
    Doctor_ID         INT       NOT NULL,
    Appointment_Date  DATETIME  NOT NULL,
    FOREIGN KEY (Patient_ID) REFERENCES patient(Patient_ID),
    FOREIGN KEY (Doctor_ID)  REFERENCES doctor(Doctor_ID)
);

CREATE TABLE appointment_audit (
    Audit_ID         INT          PRIMARY KEY AUTO_INCREMENT,
    Appointment_ID   INT,
    Patient_ID       INT,
    Doctor_ID        INT,
    Appointment_Date DATETIME,
    Action           VARCHAR(20),
    Logged_At        TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    Logged_By        VARCHAR(80)
);

SHOW TABLES;

-- ======================================================================
-- Part A, Step 2 - Stored procedure to insert patient details
-- ======================================================================
USE hospital_db;
DELIMITER //
CREATE PROCEDURE sp_add_patient (
    IN  p_name   VARCHAR(80),
    IN  p_age    INT,
    IN  p_gender VARCHAR(10),
    OUT p_id     INT
)
BEGIN
    IF p_age < 0 OR p_age > 120 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid age';
    END IF;
    INSERT INTO patient (Patient_Name, Age, Gender) VALUES (p_name, p_age, p_gender);
    SET p_id = LAST_INSERT_ID();
END //
DELIMITER ;

-- doctors are inserted directly
INSERT INTO doctor (Doctor_Name, Specialization) VALUES
 ('Dr. Anil Kulkarni','Cardiology'), ('Dr. Sunita Rao','Pediatrics'),
 ('Dr. Vikram Shah','Orthopedics'),  ('Dr. Pooja Nair','Dermatology');

-- call the procedure
CALL sp_add_patient('Ramesh Gupta', 54, 'Male',   @id1);  SELECT @id1 AS new_patient_id;
CALL sp_add_patient('Kavita Mishra', 8, 'Female', @id2);  SELECT @id2 AS new_patient_id;
CALL sp_add_patient('Suresh Patil', 37, 'Male',   @id3);
CALL sp_add_patient('Neelam Joshi', 29, 'Female', @id4);
CALL sp_add_patient('Imran Khan',   61, 'Male',   @id5);

SELECT * FROM patient;

-- ======================================================================
-- Part A, Step 3 - Trigger to maintain an appointment audit log
-- ======================================================================
USE hospital_db;
DELIMITER //
CREATE TRIGGER trg_appointment_audit
AFTER INSERT ON appointment
FOR EACH ROW
BEGIN
    INSERT INTO appointment_audit
        (Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Action, Logged_By)
    VALUES
        (NEW.Appointment_ID, NEW.Patient_ID, NEW.Doctor_ID, NEW.Appointment_Date, 'INSERT', USER());
END //
DELIMITER ;

SELECT TRIGGER_NAME, EVENT_MANIPULATION AS event, EVENT_OBJECT_TABLE AS on_table, ACTION_TIMING AS timing
FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = 'hospital_db';

-- ======================================================================
-- Part A, Step 4 - Stored procedure to display appointment details, and trigger in action
-- ======================================================================
USE hospital_db;
DELIMITER //
CREATE PROCEDURE sp_show_appointments (IN p_doctor_id INT)
BEGIN
    SELECT a.Appointment_ID, p.Patient_Name, d.Doctor_Name, d.Specialization,
           DATE_FORMAT(a.Appointment_Date, '%d-%b-%Y %H:%i') AS Appointment_Time
    FROM appointment a
    JOIN patient p ON p.Patient_ID = a.Patient_ID
    JOIN doctor  d ON d.Doctor_ID  = a.Doctor_ID
    WHERE p_doctor_id IS NULL OR a.Doctor_ID = p_doctor_id
    ORDER BY a.Appointment_Date;
END //
DELIMITER ;

INSERT INTO appointment (Patient_ID, Doctor_ID, Appointment_Date) VALUES
 (1, 1, '2026-02-02 10:00:00'),
 (2, 2, '2026-02-02 11:30:00'),
 (3, 3, '2026-02-03 09:45:00'),
 (4, 4, '2026-02-03 14:00:00'),
 (5, 1, '2026-02-04 16:15:00');

CALL sp_show_appointments(NULL);       -- all appointments
CALL sp_show_appointments(1);          -- only Dr. Anil Kulkarni

SELECT * FROM appointment_audit;       -- written automatically by the trigger

-- ======================================================================
-- Part A, Step 5 - Users, GRANT and REVOKE
-- ======================================================================
DROP USER IF EXISTS 'hosp_admin'@'localhost';
DROP USER IF EXISTS 'hosp_reception'@'localhost';
DROP USER IF EXISTS 'hosp_doctor'@'localhost';
CREATE USER 'hosp_admin'@'localhost'     IDENTIFIED BY 'Admin@123';
CREATE USER 'hosp_reception'@'localhost' IDENTIFIED BY 'Recep@123';
CREATE USER 'hosp_doctor'@'localhost'    IDENTIFIED BY 'Doctor@123';

GRANT ALL PRIVILEGES ON hospital_db.* TO 'hosp_admin'@'localhost';

GRANT SELECT ON hospital_db.patient TO 'hosp_reception'@'localhost';
GRANT SELECT ON hospital_db.doctor  TO 'hosp_reception'@'localhost';
GRANT SELECT, INSERT, UPDATE ON hospital_db.appointment TO 'hosp_reception'@'localhost';
GRANT EXECUTE ON PROCEDURE hospital_db.sp_add_patient       TO 'hosp_reception'@'localhost';
GRANT EXECUTE ON PROCEDURE hospital_db.sp_show_appointments TO 'hosp_reception'@'localhost';

GRANT SELECT ON hospital_db.patient     TO 'hosp_doctor'@'localhost';
GRANT SELECT ON hospital_db.appointment TO 'hosp_doctor'@'localhost';

SHOW GRANTS FOR 'hosp_reception'@'localhost';
REVOKE UPDATE ON hospital_db.appointment FROM 'hosp_reception'@'localhost';
SHOW GRANTS FOR 'hosp_reception'@'localhost';
SHOW GRANTS FOR 'hosp_doctor'@'localhost';
