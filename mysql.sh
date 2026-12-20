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

dnf install mysql-server -y &>>$LOG_FILE_NAME
VALIDAT $? "Installing mysql-server"

systemctl enable mysqld &>>$LOG_FILE_NAME
VALIDAT $? "Enabling Mysql Server"

systemctl start mysqld &>>$LOG_FILE_NAME
VALIDAT $? "Start Mysql Server"

mysql -h mysql.kamireddy.online -u root -pExpenseApp@1 -e 'show databases;' &>>$LOG_FILE_NAME
if [ $? -ne 0 ]
then
    mysql_secure_installation --set-root-pass ExpenseApp@1 &>>$LOG_FILE_NAME
    VALIDAT $? "Setting up root password to Mysql server"
else
    echo -e "Root password already setup ... $Y Skipping $N"
fi 









