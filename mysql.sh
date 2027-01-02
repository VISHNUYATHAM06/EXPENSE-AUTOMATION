#!/bin/bash

USERID=$( id -u)
LOGS_DIR=/home/ec2-user/shell_logs
LOGS_FILE="$LOGS_DIR/$(basename "$0").log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

R="\e[31m"
G="\e[32m"
Y="\e[33m"
B="\e[34m"
N="\e[0m"

cd /home/ec2-user/
mkdir -p shell_logs
cd /home/ec2-user/EXPENSE-AUTOMATION/ || exit 1

if [ $USERID -eq 0 ]; then
    echo -e "$TIMESTAMP $B SCRIPT $N IS $Y RUNNING $N"
else
    echo -e "$TIMESTAMP RUN THIS SCRIPT IN $R ROOT $N ACCESS"
    exit 1
fi

echo "$TIMESTAMP INSTALLING MYSQL SERVER"
dnf list installed mysql-server &>> $LOGS_FILE
if [ $? -eq 0 ]; then
    echo -e "$TIMESTAMP $B MYSQL-SEREVR $N IS ALREADY $G INSTALLED $N :"
    echo -e "$TIMESTAMP CHECKING FOR $B MYSQL-CLIENT $N"
    dnf list installed mysql &>> $LOGS_FILE
    if [ $? -eq 0 ]; then
        echo -e "$TIMESTAMP $B MYSQL-CLIENT $N IS ALREADY INSTALLED"
    else
        echo -e "$TIMESTAMP INSTALLING $B MYSQL-CLIENT $N"
        dnf install mysql -y &>> $LOGS_FILE
        echo -e "$TIMESTAMP $B MYSQL_CLIENT $N IS INSTALLED $G SUCCESSFULLY"
        exit 0
    fi
else
    echo -e "INSTALLING $B MYSQL-SERVER $N"
    dnf install mysql-server -y &>> $LOGS_FILE
    echo -e "$TIMESTAMP $B MYSQL-SERVER $N IS $Y INSTALLED $G SUCCESSFULLY $N"
    dnf install mysql -y &>> $LOGS_FILE
    echo -e "$TIMESTAMP $B MYSQL-CLIENT $N IS $Y INSTALLED $G SUCCESSFULLY $N"
fi
echo -e "$TIMESTAMP CONFIGURING $Y MYSQLD $N"
systemctl enable mysqld
systemctl start mysqld
systemctl status mysqld &>> LOGS_FILE
echo -e "$TIMESTAMP $B MYSQL $N IS $Y RUNNING $N $G SUCCESSFULLY $N"
mysql_secure_installation --set-root-pass ExpenseApp@1
echo -e "$TIMESAMP $Y ROOT-PASS: $G ExpenseApp@1 $N"