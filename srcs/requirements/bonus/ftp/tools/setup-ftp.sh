#!/bin/sh

FTP_USER=$(cat /run/secrets/ftp_user)
FTP_PASS=$(cat /run/secrets/ftp_password)

FTP_HOME=/var/www/html

mkdir -p /run/vsftpd/empty
chmod 755 /run/vsftpd/empty

if ! id "$FTP_USER" >/dev/null 2>&1; then
    adduser -D -s /bin/false "$FTP_USER"
fi


echo "$FTP_USER:$FTP_PASS" | chpasswd

chown -R "$FTP_USER:$FTP_USER" /var/www/html
chmod -R 755 /var/www/html


mkdir -p /etc/vsftpd
echo "$FTP_USER" > /etc/vsftpd/user_list
chmod 644 /etc/vsftpd/user_list

exec vsftpd /etc/vsftpd/vsftpd.conf