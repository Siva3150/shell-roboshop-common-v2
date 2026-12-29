#!/bin/bash  

source ./common.sh 

check_root
VALIDATE
print_total_time


dnf module enable mysql:8.4 -y &>>$LOG_FILE 
VALIDATE $? "Enabling mysql-8.4"

dnf install mysql-server -y &>>$LOG_FILE 
VALIDATE $? "Installing mysql"

systemctl enable mysqld &>>$LOG_FILE 
VALIDATE $? "Enabling mysql"

systemctl start mysqld &>>$LOG_FILE 
VALIDATE $? "Starting mysql"

mysql_secure_installation --set-root-pass RoboShop@1 &>>$LOG_FILE 
VALIDATE $? "Setting root password"

