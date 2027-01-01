#!/bin/bash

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

# Logging
exec > >(tee -a "$LOGS_FILE") 2>&1

echo -e "$TIMESTAMP CHECKING WHETHER YOU HAVE $Y PERMISSION $N OR NOT"

# AWS validation
if ! aws sts get-caller-identity &>/dev/null; then
    echo -e "$TIMESTAMP PLEASE CONFIGURE $Y AWS $N BEFORE RUNNING $B SCRIPT $N"
    exit 1
else
    echo -e "$TIMESTAMP AWS CONFIGURED. ENTER DETAILS TO CREATE $B INSTANCE $N"
fi

# Launching instance
read -r -p "SELECT START INSTANCE TYPE [NEW/OLD] (N/O): " ins

if [ "$ins" == "N" ]; then

    read -r -p "ENTER INSTANCE NAME: " name
    read -r -p "ENTER IMAGE ID ALONG AMI ID: " ami
    read -r -p "ENTER INSTANCE TYPE: " it
    read -r -p "ENTER SECURITY GROUP NAME: " sg

    echo -e "$TIMESTAMP CREATING $G NEW INSTANCE $N"

    instance_id=$(aws ec2 run-instances \
        --image-id "$ami" \
        --instance-type "$it" \
        --security-groups "$sg" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$name}]" \
        --query 'Instances[0].InstanceId' \
        --output text)

    if [ $? -ne 0 ] || [ -z "$instance_id" ] || [ "$instance_id" == "None" ]; then
        echo -e "$R INSTANCE CREATION FAILED $N"
        exit 1
    fi

    echo -e "$G INSTANCE CREATED SUCCESSFULLY $N"
    echo "INSTANCE ID: $instance_id"

    aws ec2 wait instance-running --instance-ids "$instance_id"

    echo -e "$TIMESTAMP $G NEW INSTANCE IS RUNNING $N"

elif [ "$ins" == "O" ]; then

    echo -e "$TIMESTAMP COPY THE $B INSTANCE ID $N FROM THE $Y TABLE !!!!!"

    aws ec2 describe-instances \
        --query "Reservations[].Instances[].[InstanceId,Tags[?Key=='Name'].Value | [0],State.Name]" \
        --output table

    read -r -p "PASTE THE FULL $B INSTANCE ID $N : " id

    if [ -z "$id" ]; then
        echo -e "$R INSTANCE ID CANNOT BE EMPTY $N"
        exit 1
    fi

    state=$(aws ec2 describe-instances \
        --instance-ids "$id" \
        --query "Reservations[0].Instances[0].State.Name" \
        --output text)

    if [ $? -ne 0 ] || [ "$state" == "None" ]; then
        echo -e "$R INVALID INSTANCE ID OR AWS ERROR $N"
        exit 1
    fi

    if [ "$state" == "running" ]; then

        echo -e "$TIMESTAMP $B INSTANCE $N IS ALREADY $G RUNNING $N"

    elif [ "$state" == "stopped" ]; then

        echo -e "$Y CONNECTING..........$N"

        aws ec2 start-instances --instance-ids "$id"

        if [ $? -ne 0 ]; then
            echo -e "$R FAILED TO START INSTANCE $N"
            exit 1
        fi

        aws ec2 wait instance-running --instance-ids "$id"

        echo -e "$TIMESTAMP $G INSTANCE IS RUNNING NOW $N"

    else

        echo -e "$R INSTANCE IS IN $state STATE. CANNOT START. $N"
        exit 1

    fi

else

    echo -e "$R WRONG INPUT. SELECT N OR O $N"
    exit 1

fi

echo -e "$TIMESTAMP $G DONE $N"

# Display final instance details
aws ec2 describe-instances \
    --instance-ids "${instance_id:-$id}" \
    --query "Reservations[].Instances[].[InstanceId,Tags[?Key=='Name'].Value | [0],State.Name,PublicIpAddress]" \
    --output table






#!/bin/bash

# LOGS_DIR=/home/ec2-user/shell_logs
# LOGS_FILE="$LOGS_DIR/$0.log"
# TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

# R="\e[31m"
# G="\e[32m"
# Y="\e[33m"
# B="\e[34m"
# N="\e[0m"

# cd /home/ec2-user/
# mkdir -p shell_logs
# cd /home/ec2-user/EXPENSE-AUTOMATION/

# echo -e "$TIMESTAMP CHECKING WEATHER YOU HAVE $Y PERMISSION $N OR NOT"

# aws sts get-caller-identity &>> $LOGS_FILE

#     if [ $? -ne 0 ]; then
#         echo -e "$TIMESTAM PLEASE CONFIGURE $Y AWS $N BEFORE RUNNING $B SCRIPT $N "
#         exit 1
#     else
#         echo -e "$TIMESTAMP AWS CONFIGURED ENTER DETAILS TO CREATE $B INSTANCE $N"
#     fi
# #launching instance
# read -r -p "SELECT START INSTANCE TYPE [NEW/OLD] (N/O): " ins

# if [ "$ins" == "N" ]; then
#     read -r -p "ENTER INSTANCE NAME: " name
#     read -r -p "ENTER IMAGE ID ALONG AMI ID: " ami
#     read -r -p "ENTER INSTANCE TYPE: " it
#     read -r -p "ENTER SECURITY GROUP NAME: " sg

#     aws ec2 run-instances \
# --image-id "$ami" \
# --instance-type "$it" \
# --security-groups "$sg" \
# --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$name}]" \
# --query 'Instances[0].InstanceId' \
# --output text 

#     elif 
#     [ "$ins" == "O" ]; then
#     echo -e "$TIMESTAMP COPY THE $B INSTANCE ID $N FROM THE $Y TABLE !!!!!"
#     aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,Tags[?Key=='Name'].Value | [0],State.Name]" --output table
#     read -r -p "$TIMESTAMP PASTE THE FULL $B INSTANCE ID $N : " id
#     aws ec2 describe-instances --instance-ids $id --query "Reservations[].Instances[].[InstanceId,State.Name]" --output text
#     if [ $id == "$id     running"]; then
#         echo "$TIMESTAMP $B INSTANCE $N IS ALREADY $G RUNNING $N "
#     else
#         echo "$Y CONNECTTINGGG..........$N"
#     aws ec2 start-instances --instance-ids $id &>> LOGS_FILE
#     echo "$TIMESTAMP INSTANCE IS RUNNING NOW"
#     exit 1
# fi

# echo "done"
# #aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,State.Name]" --output table 