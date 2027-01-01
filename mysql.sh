#!/bin/bash

USER_ID=( id -u )
R="\e[31m"
G="\e[32m"
Y="\e[33m"
B="\e[34m"
N="\e[0m"
LOGS_DIR=/home/ec2-user/shell_logs
LOGS_FILE="$LOGS_DIR/$0.log"
TIME_STAMP=date "+%Y-%m-%d H%:M%:%S"

for ( $USER_ID -eq 0 ); then
    echo -e "$TIMESTAMP $R [ACCESS DENIED] $N PLEASE RUN THIS IN $R ROOT $N ACCESS !!!"