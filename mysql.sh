#!/bin/bash

USER_ID=$(id -u)
R="\e[31m"
G="\e[32m"
Y="\e[33m"
B="\e[34m"
N="\e[0m"
LOGS_DIR=/home/ec2-user/shell_logs
LOGS_FILE="$LOGS_DIR/$0.log"
TIMESTAMP=$(date "+%Y-%m-%d H%:M%:%S")

cd /home/ec2-user/
mkdir -p shell_logs
cd /home/ec2-user/EXPENSE-AUTOMATION/

if ( $USER_ID -ne 0 ); then &>> $LOGS_FILE
    echo -e "$TIMESTAMP $R [ACCESS DENIED] $N PLEASE RUN THIS IN $R ROOT $N ACCESS !!!"
    exit 1
else
    echo -e "$TIMESTAMP RUNNING $B SERVICE $Y PLEASE WAIT $N !! "
fi