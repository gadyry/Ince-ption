# the penultimate stable version of Alpine.
FROM alpine:3.22

RUN apk add --no-cache mariadb mariadb-client

RUN mkdir -p /var/lib/mysql /run/mysqld \
    && chown -R mysql:mysql /var/lib/mysql /run/mysqld

COPY --chmod=644  conf/maria-sharapova.conf /etc/my.cnf.d/mariadb-server.cnf
COPY --chmod=755 tools/db_maria.sh /usr/local/bin/

EXPOSE 3306

ENTRYPOINT ["db_maria.sh"]