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

echo -e "$TIMESTAMP CHECKING WEATHER YOU HAVE $Y PERMISSION $N OR NOT"
    aws ec2 sts get-caller-identity &>> $LOGS_FILE
    if [ $? -ne 0 ]; then
        echo -e "$TIMESTAM PLEASE CONFIGURE $Y AWS $N BEFORE RUNNING $B SCRIPT $N "
        exit 1
    else
        echo -e "$TIMESTAMP AWS CONFIGURED ENTER DETAILS FOR NEW $B INSTANCE $N"
    fi
#launching instance
read -r -p "SELECT START INSTANCE TYPE [NEW/OLD] (N/O): " ins

if [ "$ins" == "N" ]; then
    read -r -p "ENTER INSTANCE NAME: " name
    read -r -p "ENTER IMAGE ID ALONG AMI ID: " ami
    read -r -p "ENTER INSTANCE TYPE: " it
    read -r -p "ENTER SECURITY GROUP NAME: " sg

    aws ec2 run-instances \
--image-id "$ami" \
--instance-type "$it" \
--security-groups "$sg" \
--tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$name}]" \
--query 'Instances[0].InstanceId' \
--output text | tee >>& $LOGS_FILE

    elif 
    [ "$ins" == "O" ]; then
    echo -e "$TIMESTAMP COPY THE $B INSTANCE ID $N FROM THE $Y TABLE !!!!!"
    aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,Tags[?Key=='Name'].Value | [0],State.Name]" --output table
    read -r -p "$TIMESTAMP PASTE THE FULL $B INSTANCE ID $N : " id
    aws ec2 describe-instances --instance-ids $id --query "Reservations[].Instances[].[InstanceId,State.Name]" --output text
    if [ $id == "$id     running"]; then
        echo "$TIMESTAMP $B INSTANCE $N IS ALREADY $G RUNNING $N "
    else
        echo "$Y CONNECTTINGGG..........$N"
    aws ec2 start-instances --instance-ids $id &>> LOGS_FILE
    echo "$TIMESTAMP INSTANCE IS RUNNING NOW"
    exit 1
fi

echo "done"
#aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,State.Name]" --output table 