#!/bin/bash  

source ./common.sh

check_root
#VALIDATE
print_total_time

cp mongo.repo /etc/yum.repos.d/mongo.repo &>>$LOG_FILE
VALIDATE $? "Adding mongo repo"

dnf install mongodb-org -y &>>$LOG_FILE
VALIDATE $? "Installing MongoDB"

systemctl enable mongod &>>$LOG_FILE
VALIDATE $? "Enabling MongoDB"

systemctl start mongod &>>$LOG_FILE
VALIDATE $? "Starting MongoDB" 

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf &>>$LOG_FILE
VALIDATE $? "Allowing remote connections to MongoDB" 

systemctl restart mongod &>>$LOG_FILE
VALIDATE $? "Restarting MongoDB"