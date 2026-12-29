#!/bin/bash  

source ./common.sh 

check_root
VALIDATE

dnf module disable nginx -y &>>LOG_FILE
VALIDATE $? "Disabling nginx"

dnf module enable nginx:1.26 -y &>>LOG_FILE
VALIDATE $? "Enabling Nginx-1.26"

dnf install nginx -y &>>LOG_FILE
VALIDATE $? "Installing nginx"

systemctl enable nginx &>>LOG_FILE
VALIDATE $? "Enabling nginx"

systemctl start nginx &>>LOG_FILE
VALIDATE $? "Starting nginx"

rm -rf /usr/share/nginx/html/*  &>>LOG_FILE
VALIDATE $? "Removing default nginx content" 

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip &>>LOG_FILE
VALIDATE $? "Downloading frontend code"

cd /usr/share/nginx/html &>>LOG_FILE
VALIDATE $? "Going to html directory"

unzip /tmp/frontend.zip &>>LOG_FILE
VALIDATE $? "Unzipping frontend code"

cp $SCRIPT_DIR/roboshop.conf /etc/nginx/default.d/roboshop.conf &>>LOG_FILE
VALIDATE $? "Copied roboshop configuration file"

nginx -t &>> $logs_file
validate $? "Nginx Configuration"

systemctl restart nginx &>>LOG_FILE
VALIDATE $? "Restarting nginx"

print_total_time