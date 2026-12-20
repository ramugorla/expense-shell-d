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


dnf install nginx -y &>>$LOG_FILE_NAME
VALIDAT $? "Installing nginx"

systemctl enable nginx &>>$LOG_FILE_NAME
VALIDAT $? "enabling nginx"

systemctl start nginx &>>$LOG_FILE_NAME
VALIDAT $? "start nginx"

rm -rf /usr/share/nginx/html/* &>>$LOG_FILE_NAME
VALIDAT $? "Removing default html in html directory"


curl -o /tmp/frontend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-frontend-v2.zip &>>$LOG_FILE_NAME
VALIDAT $? "Downloading code"

dnf install zip -y   &>>$LOG_FILE_NAME
VALIDAT $? "Installing zip"

cd /usr/share/nginx/html 
VALIDATE $? "Moving to HTML directory"

unzip /tmp/frontend.zip  &>>$LOG_FILE_NAME
VALIDAT $? "Unzip"

cp /home/ec2-user/expense-shell-d/expense.conf /etc/nginx/default.d/expense.conf
VALIDAT $? "creating systemctl service"

systemctl restart nginx  &>>$LOG_FILE_NAME
VALIDAT $? "nginx service restarting"
