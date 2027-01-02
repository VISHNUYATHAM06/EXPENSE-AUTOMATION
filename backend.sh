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
dnf list installed nodejs &>> $LOGS_FILE
if [ $? -ne 0 ]; then
echo -e "$TIMESTAMP INSTALLING $B NODEJS $Y VERSION $N :20 "
dnf module disable nodejs -y &>> $LOGS_FILE
dnf module enable nodejs:20 -y &>> $LOGS_FILE
dnf install nodejs -y &>> $LOGS_FILE
else
    echo -e "$TIMESTAMP $Y NODEJS $B v-20 $N ALREADY $G INSTALLED $N"
fi
node -v
echo -e "$TIMESTAMP $B NODEJS $Y INSTALLED $G SUCCESSFULLY $N"

mkdir -p /app
useradd --system --home /app --shell /sbin/nologin --comment "expense system user" expense
echo -e "$TIMESTAMP CREATED APPLICATION $B USER $N"
curl -o /tmp/backend.tar.gz https://raw.githubusercontent.com/daws-90s/expense-documentation/refs/heads/main/artifacts/expense-backend-v3.tar.gz &>> $LOGS_FILE
echo -e "$TIMESTAMP $Y EXTRACTING $B FILES $N"
cd /app
tar -xzf /tmp/backend.tar.gz --strip-components=1 &>> $LOGS_FILE
echo -e "$TIMESTAMP $Y EXTRACTION $N IS $G SUCCESSFULL $N"
echo -e "$TIMESTAMP INSTALLING $Y DEPENDENCIES $N"
npm install &>> $LOGS_FILE
if [ $? -eq 0 ]; then
echo -e "$TIMESTAMP $Y DEPENDENCIES $N INSTALLED $G SUCCESSFULLY $N"
else
echo -e "$TIMESTAMP $Y DEPENDENCIES $N NOT INSTALLED [$R ERROR $N]"
exit 1
fi
echo -e "$TIMESTAMP $Y LOADING $B DATABASE $N SCHEMA"
sudo rm -r -f /etc/systemd/system/backend.service
cd /home/ec2-user/EXPENSE-AUTOMATION/ || exit 1
sudo cp backend.service /etc/systemd/system/
cd /app
echo -e "$TIMESTAMP INSTALLING $B MYSQL $N"
 dnf install mysql -y &>> $LOGS_FILE
mysql -h db.vishnuyatham.online -u root -pExpenseApp@1 < /app/schema/backend.sql
echo -e "$TIMESTAMP CHECKING $B SYSTEM $Y SERVICES $N"
systemctl daemon-reload
systemctl enable backend
systemctl start backend

curl http://localhost:8080/health


#VERFICTAION
echo -e "$TIMESTAMP CONNECTING TO $B MYSQL $N"
if mysql -h db.vishnuyatham.online -u root -pExpenseApp@1 >> "$LOGS_FILE" 2>&1 <<'SQL'
SHOW DATABASES;

USE transactions;

SHOW TABLES;

DESCRIBE transactions;

SELECT * FROM transactions LIMIT 20;
SQL
then
    echo -e "$TIMESTAMP MYSQL $Y CONNECTED $G SUCCESSFULLY$N"
else
    echo -e "$TIMESTAMP MYSQL CONNECTION OR QUERY FAILED"
    exit 1
fi

if [ $? -eq 0 ]; then
echo -e "$TIMESTAMP $Y BACKEND $N IS $Y RUNNING $G SUCCCESSFULLY $N"
else 
echo -e "$TIMESTAMP MAY BE SOME $R ERRORS $Y CHECK $LOGSFILE $N"
fi
