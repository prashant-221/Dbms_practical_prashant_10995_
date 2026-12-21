#!/bin/bash
# Step 11b - Privileges in effect (login as the read-only user)
echo '$ mysql -u result_viewer -p result_db'
echo "mysql> SELECT COUNT(*) FROM student;"
mysql -t -uresult_viewer -p'View@123' result_db -e "SELECT COUNT(*) AS students FROM student;" 2>&1
echo "mysql> DELETE FROM student WHERE Student_ID = 1;"
mysql -t -uresult_viewer -p'View@123' result_db -e "DELETE FROM student WHERE Student_ID = 1;" 2>&1
