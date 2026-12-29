#!/bin/bash  

source ./common.sh 

app_name=catalogue

check_root
VALIDATE
app_set_up
nodejs
systemd_setup


#echo "$(timestamp) [INFO] ==== Script started Execution =====" | tee -a $logs_file


cp $SCRIPT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Copying mongo repo"

dnf install mongodb-mongosh -y &>>LOG_FILE
VALIDATE $? "Installing MongoDB client" 

product_count=$(mongosh --host "$MONGODB_HOST" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>> "$LOG_FILE")
VALIDATE $? "Connecting to MongoDB"

if [ $product_count -eq 0 ]; then 
   mongosh --host $MONGODB_HOST </app/db/master-data.js &>>LOG_FILE
   VALIDATE $? "Loading Catalogue products"
else 
   echo -e "$(timestamp) [INFO] Catalogue products are already loaded ... $Y Skipping $N"
fi 

app_restart
print_total_time