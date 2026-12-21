# DBMS Practical Assignment - 3rd Semester

One practical from each of the five units. Every folder contains the SQL / script files, the ER diagram (where required),
the raw text output of the run, and terminal screenshots in `screenshots/`.

| # | Unit | Practical | Folder |
|---|------|-----------|--------|
| 1 | Introduction to DBMS | College database using the ER model, three-schema architecture | `practical1_college_er_model` |
| 2 | ER and Relational Model | Library database, ER-to-relational mapping, relational algebra | `practical2_library_relational_algebra` |
| 3 | SQL Programming | Student result management (DDL, DML, DCL, TCL, joins, views, index) | `practical3_student_result_sql` |
| 4 | Normalization and Transactions | Online shopping: 1NF-BCNF, COMMIT / ROLLBACK / SAVEPOINT, ACID | `practical4_normalization_transactions` |
| 5 | Programming, Security, Modern DBs | Hospital system: procedures, triggers, GRANT/REVOKE, backup, MongoDB | `practical5_hospital_mysql_mongodb` |

The full written report is `DBMS_Practical_Assignment_Solved.docx`.

## How to run

MySQL practicals (each script recreates its own database from scratch). `--force` is needed because the scripts
deliberately include statements that violate constraints, to prove the constraints work:

```bash
mysql -u root -p --force < practical1_college_er_model/practical.sql
mysql -u root -p --force < practical2_library_relational_algebra/practical.sql
mysql -u root -p --force < practical3_student_result_sql/practical.sql
mysql -u root -p --force < practical4_normalization_transactions/practical.sql
mysql -u root -p --force < practical5_hospital_mysql_mongodb/practical.sql
```

Some steps are shell commands (restricted-user login, mysqldump backup and restore). They are in
`shell_commands.sh` inside practical 3 and practical 5. Run them after the matching `practical.sql`.

MongoDB (Practical 5, Part B):

```bash
mongosh practical5_hospital_mysql_mongodb/mongodb/hospital.js
```

`mongodb/hospital_commands.txt` has the same commands for pasting into an interactive `mongosh` session.

## Notes
* The MongoDB screenshots (`p5b_*`) were generated with a MongoDB-compatible engine; run `hospital.js` on a real MongoDB server for native screenshots.
* Passwords used for demo users in the scripts are sample values only.
