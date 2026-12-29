#!/bin/bash  

source ./common.sh 

app_name=shipping 

check_root
app_set_up
java_set_up
systemd_setup


dnf install mysql -y &>>LOG_FILE
VALIDATE $? "Installing MySQL client"

count=$(mysql -h "mysql.$domain_name" -u root -pRoboShop@1 -N -B -e "SELECT COUNT(*) FROM cities.cities;" 2>> $logs_file ) &>>LOG_FILE
if [ -z "$count" ] || [ "$count" -eq 0 ]; then
    mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/master-data.sql &>>LOG_FILE
    VALIDATE $? "Loading shipping data"
else
    echo -e "$(timestamp) [INFO] Master data already loaded...${Y}SKIPPING${N}"
fi

mysql -h "mysql.$domain_name" -uroot -pRoboShop@1 < /app/db/app-user.sql &>>LOG_FILE
VALIDATE $? "Creating APP user"

# systemctl daemon-reload &>> $logs_file 
# VALIDATE $? "Daemon reload"

# systemctl enable shipping &>> $logs_file
# systemctl restart shipping &>> $logs_file
# VALIDATE $? "Restarting/Starting shipping"

app_restart
print_total_time