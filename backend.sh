#!/bin/bash 

USERID=$(id -u)

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[37m"

if [ $USERID -ne 0 ]
then 
    echo -e " $R Error:: $N User should have root access to run the script"
fi 

LOGS_FOLDER="/home/ec2-user/expense-logs"
LOG_FILE=$(echo $0 | cut -d "." -f1)
TIMESTAMP=$(date +%Y-%m-%d-%H-%M-%S)
LOG_FILE_NAME="$LOGS_FOLDER/$LOG_FILE-$TIMESTAMP.log"


mkdir -p $LOGS_FOLDER 

VALIDAT(){
    if [ $1 -ne 0 ]
    then
        echo -e " $2 ... $R Failure $N"
    else
        echo -e " $2 ... $G Success $N"
    fi 
}


dnf module disable nodejs -y &>>$LOG_FILE_NAME
VALIDAT $? "Disabling nodejs 16"

dnf module enable nodejs:20 -y &>>$LOG_FILE_NAME
VALIDAT $? "Enabling nodejs 20 version"

dnf install nodejs -y &>>$LOG_FILE_NAME
VALIDAT $? "Installing Nodejs"

id expense &>>$LOG_FILE_NAME
if [ $? -ne 0 ]
then
    useradd expense &>>$LOG_FILE_NAME
    VALIDAT $? "Creating expense user"
else
    echo -e "Expense user already exist ... $Y Skipping $N"
fi 

mkdir -p /app &>>$LOG_FILE_NAME
VALIDAT $? "Creating app directory"

dnf install zip -y &>>$LOG_FILE_NAME
VALIDAT $? "Installing zip"

curl -o /tmp/backend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-backend-v2.zip &>>$LOG_FILE_NAME
VALIDATE $? "Downloading backend"

cd /app
rm -rf /app/*

unzip /tmp/backend.zip &>>$LOG_FILE_NAME
VALIDATE $? "unzip backend"

npm install &>>$LOG_FILE_NAME
VALIDATE $? "Installing dependencies"

cp /home/ec2-user/expense-shell-d/backend.service /etc/systemd/system/backend.service 
VALIDAT $? "creating systemctl service"

dnf install mysql -y &>>$LOG_FILE_NAME
VALIDATE $? "Installing MySQL Client"

mysql -h mysql.kamireddy.online -u root -pExpenseApp@1 < /app/schema/backend.sql &>>$LOG_FILE_NAME
VALIDATE $? "Setting up the transactions schema and tables"

systemctl daemon-reload &>>$LOG_FILE_NAME
VALIDATE $? "Daemon Reload"

systemctl enable backend &>>$LOG_FILE_NAME
VALIDATE $? "Enabling backend"

systemctl restart backend &>>$LOG_FILE_NAME
VALIDATE $? "Starting Backend"



