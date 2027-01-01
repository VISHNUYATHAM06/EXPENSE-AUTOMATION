#!/bin/bash

USERID=$(id -u)
LOGS_DIR=/home/ec2-user/shell_logs
LOGS_FILE="$LOGS_DIR/$0.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

R="\e[31m"
G="\e[32m"
Y="\e[33m"
B="\e[34m"
N="\e[0m"

cd /home/ec2-user/
mkdir -p shell_logs
cd /home/ec2-user/EXPENSE-AUTOMATION/

if [ $USERID -ne 0 ]; then
    echo -e "$TIMESTAMP $R [ACCESS DENIED] $N PLEASE RUN THIS IN $R ROOT $N ACCESS !!!"
    exit 1
else
    echo -e "$TIMESTAMP RUNNING $B SERVICE $N !! "
fi
#launching instance
read -r -p "SELECT INSTANCE TYPE [NEW/OLD] (N/O): " ins

if [ "$ins" == "N" ]; then
    echo -e "$TIMESTAMP ENTER DETAILS FOR NEW $B INSTANCE $N"
    source ./home/ec2-user/shell-practice/instance.sh
    INSTANCE

    elif 
    [ "$ins" == "O" ]; then
    echo "OLD"
    else
    echo "WRONG INPUT"
    exit 1
fi

echo "done"
#aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,State.Name]" --output table 