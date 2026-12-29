#!/bin/bash 

USERID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

LOGS_FOLDER="/var/log/shell-roboshop"
SCRIPT_NAME=$( echo $0 | cut -d "." -f1 )
SCRIPT_DIR=$PWD 
LOG_FILE="$LOGS_FOLDER/$SCRIPT_NAME.log" #/var/log/shellscript/18-logs.log 
domain_name="sivadevops.fun"
#$app_name_HOST="${app_name}.${domain_name}"
MONGODB_HOST="mongodb.sivadevops.fun"
START_TIME=$(date +%s)


mkdir -p $LOGS_FOLDER
echo "Script started excuted at: $(date)" |  tee -a $LOG_FILE

check_root(){

if [ $USERID -ne 0 ]; then 
  echo "ERROR: please run this script with root access" 
  exit 1 # failure is other than 0
fi 

}

VALIDATE(){ # functions receive inputs through args just like shell script args

if [ $1 -ne 0 ]; then 
  echo -e "installing $2 is $R failure $N" | tee -a $LOG_FILE
  exit 1 # failure is other than 0
else 
  echo -e "installing $2 is $G success $N" | tee -a $LOG_FILE
fi 

}


### application codes ###

nodejs_setup(){

dnf module disable nodejs -y &>>LOG_FILE
VALIDATE $? "Disabling NodeJS"

dnf module enable nodejs:24 -y &>>LOG_FILE
VALIDATE $? "Enabling NodeJS 24"

dnf install nodejs -y &>>LOG_FILE
VALIDATE $? "Installing NodeJS"

npm install &>>LOG_FILE
VALIDATE $? "Installing Dependencies"

}

java_set_up(){

dnf module enable maven:3.9 -y &>> $logs_file
dnf install maven java-25-openjdk-devel -y &>> $logs_file
VALIDATE $? "Installing Java and Maven"

alternatives --set java "/usr/lib/jvm/java-25-openjdk/bin/java" &>> $logs_file 
VALIDATE $? "Setting Java 25 as default Java version"

echo "export JAVA_HOME=$(dirname $(dirname $(readlink -f /usr/bin/java)))" > /etc/profile.d/java.sh
source /etc/profile.d/java.sh &>> $logs_file
echo $JAVA_HOME &>> $logs_file
VALIDATE $? "Setting JAVA_HOME for maven"

mvn clean package &>> $logs_file
VALIDATE $? "Installing dependencies"

mv target/shipping.jar shipping.jar &>> $logs_file
VALIDATE $? "Moving shipping.jar file"

}

python_set_up(){

dnf install python3.14 python3.14-pip -y &>>LOG_FILE
VALIDATE $? "Installing Python 3.14"

python3.14 -m venv /app/.venv &>>LOG_FILE
VALIDATE $? "Creating virtual environment"

/app/.venv/bin/pip install -r requirements.txt &>>LOG_FILE
VALIDATE $? "Installing dependencies"

}



app_set_up(){

id roboshop &>>LOG_FILE
if [ $? -ne 0 ]; then 
  useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>LOG_FILE
  VALIDATE $? "Creating System User" 
else 
  echo -e "System user already exists... $Y Skipping $N"
fi 

mkdir -p /app
VALIDATE $? "Creating app directory"

curl -L -o /tmp/$app_name.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/$app_name-v4.zip &>>LOG_FILE
VALIDATE $? "Downloading $app_name Code"

cd /app
VALIDATE $? "Changing to app directory"

rm -rf /app/* &>>LOG_FILE
VALIDATE $? "Removing existing code"

unzip /tmp/$app_name.zip &>>LOG_FILE
VALIDATE $? "Unzip $app_name code"
}

systemd_setup(){

cp $SCRIPT_DIR/$app_name.service /etc/systemd/system/$app_name.service &>>LOG_FILE
VALIDATE $? "Copying $app_name systemctl service"

systemctl daemon-reload &>>LOG_FILE
VALIDATE $? "System Daemon-reload"

systemctl enable $app_name &>>LOG_FILE
systemctl start $app_name &>>LOG_FILE
VALIDATE $? "Enable and start $app_name"
}

app_restart(){

systemctl restart $app_name
VALIDATE $? "Restarting $app_name"

}

print_total_time(){

START_TIME=$(date +%s)
END_TIME=$(date +%s)
TOTAL_TIME=$(( $END_TIME - $START_TIME ))
echo "Script ended executed at: $(date)" |  tee -a $LOG_FILE

}