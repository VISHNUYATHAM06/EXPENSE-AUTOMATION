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

 if [ $USERID -eq 0 ]; then
    echo -e "$TIMESTAMP $B SCRIPT $N IS $Y RUNNING $N"
else
    echo -e "$TIMESTAMP RUN THIS SCRIPT IN $R ROOT $N ACCESS"
    exit 1
fi
echo -e "$TIMESTAMP $Y CHECKING $B NGINX $N INSTALLED OR NOT"
dnf list installed nginx

if [ $? -ne 0 ]; then
echo -e "$TIMESTAMP $Y INSTALLING $B NGINX$N"
dnf install nginx -y &>> $LOGS_FILE
else
echo -e "$TIMESTAMP $B NGINX $N IS ALREADY $Y INSTALLED$N"
fi
echo -e " $TIMESTAMP $Y ENABLEING $B NGINX$N"
systemctl enable nginx &>> $LOGS_FILE
systemctl start nginx &>> $LOGS_FILE

echo -e "$TIMESTAMP REMOVEING $Y FRONTEND $G CONTENT$N"
rm -rf /usr/share/nginx/html/* &>> $LOGS_FILE

echo -e "$TIMESTAMP $G DOWNLOADING $Y PACKAGE $N"
curl -o /tmp/frontend.tar.gz https://raw.githubusercontent.com/daws-90s/expense-documentation/refs/heads/main/artifacts/expense-frontend-v3.tar.gz &>> $LOGS_FILE

echo -e "$TIMESTAMP $Y EXTRACTING $N HTML FILES"
cd /usr/share/nginx/html 
tar -xzf /tmp/frontend.tar.gz --strip-components=1 &>> $LOGS_FILE

udo rm -r -f /etc/nginx/default.d/expense.conf
cd /home/ec2-user/EXPENSE-AUTOMATION/ || exit 1
sudo cp expense.conf /etc/nginx/default.d/

nginx -t
if [ $? -eq 0 ]; then
    echo -e "$TIMESTAMP $B NGINX $Y CONFIGURED $G SUCCESSFULLY$N"
else
    echo -e "$TIMESTAMP $B NGINX $Y CONFIGURATION $N IS $R FAILED$N CHECK $LOGS_FILE"
exit 1
fi 
echo -e "$TIMESTAMP $Y RESTARTING $B NGINX $N"
systemctl restart nginx

echo -e "$TIMESTAMP $Y VERFICATION$N"

curl http://localhost/api/health