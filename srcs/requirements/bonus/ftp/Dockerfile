FROM alpine:3.22

RUN apk add --no-cache vsftpd

COPY --chmod=644 conf/vsftpd.conf /etc/vsftpd/vsftpd.conf
COPY --chmod=755 tools/setup-ftp.sh /usr/local/bin/

EXPOSE 21 30000-30009

ENTRYPOINT ["setup-ftp.sh"]