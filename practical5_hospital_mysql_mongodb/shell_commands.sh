#!/bin/bash
# Part A, Step 6 - Testing the privileges
echo "\$ mysql -u hosp_doctor -p hospital_db"
echo "mysql> SELECT COUNT(*) FROM appointment;"
mysql -t -uhosp_doctor -p'Doctor@123' hospital_db -e "SELECT COUNT(*) AS appointments FROM appointment;" 2>&1
echo "mysql> DELETE FROM appointment WHERE Appointment_ID = 1;"
mysql -t -uhosp_doctor -p'Doctor@123' hospital_db -e "DELETE FROM appointment WHERE Appointment_ID = 1;" 2>&1
echo
echo "\$ mysql -u hosp_reception -p hospital_db"
echo "mysql> INSERT INTO appointment (Patient_ID, Doctor_ID, Appointment_Date) VALUES (2, 4, '2026-02-05 12:00:00');"
mysql -t -uhosp_reception -p'Recep@123' hospital_db -e "INSERT INTO appointment (Patient_ID, Doctor_ID, Appointment_Date) VALUES (2, 4, '2026-02-05 12:00:00');" 2>&1
echo "mysql> SELECT Appointment_ID, Action, Logged_By FROM appointment_audit ORDER BY Audit_ID DESC LIMIT 2;   (as root)"
mysql -t -uroot hospital_db -e "SELECT Appointment_ID, Action, Logged_By FROM appointment_audit ORDER BY Audit_ID DESC LIMIT 2;" 2>&1
echo "mysql> DELETE FROM appointment WHERE Appointment_ID = 6;   (as hosp_reception)"
mysql -t -uhosp_reception -p'Recep@123' hospital_db -e "DELETE FROM appointment WHERE Appointment_ID = 6;" 2>&1

# Part A, Step 7 - Database backup and recovery
mkdir -p backup
echo '$ mysqldump -u root --routines --triggers hospital_db > backup/hospital_db_backup.sql'
mysqldump -uroot --routines --triggers hospital_db > backup/hospital_db_backup.sql && echo "[backup completed]"
ls -lh backup/hospital_db_backup.sql
echo
echo '$ head -n 22 backup/hospital_db_backup.sql'
head -n 22 backup/hospital_db_backup.sql | cut -c1-96
echo
echo '$ mysql -u root -e "DROP DATABASE hospital_db;"      # simulate data loss'
mysql -uroot -e "DROP DATABASE hospital_db;"
mysql -uroot -e "SHOW DATABASES LIKE 'hospital_db';" ; echo "[hospital_db no longer exists]"
echo
echo '$ mysql -u root -e "CREATE DATABASE hospital_db;"'
mysql -uroot -e "CREATE DATABASE hospital_db;"
echo '$ mysql -u root hospital_db < backup/hospital_db_backup.sql   # recovery'
mysql -uroot hospital_db < backup/hospital_db_backup.sql && echo "[restore completed]"
echo
mysql -t -uroot hospital_db -e "SELECT (SELECT COUNT(*) FROM patient) AS patients, (SELECT COUNT(*) FROM doctor) AS doctors, (SELECT COUNT(*) FROM appointment) AS appointments, (SELECT COUNT(*) FROM appointment_audit) AS audit_rows; SELECT ROUTINE_NAME, ROUTINE_TYPE FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='hospital_db'; SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='hospital_db';"
