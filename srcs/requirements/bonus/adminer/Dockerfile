FROM alpine:3.22

RUN apk add --no-cache php83 php83-mysqli php83-session wget

RUN mkdir -p /var/www/html && \
    wget -q https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php -O /var/www/html/index.php && \
    chown -R nobody:nobody /var/www/html

EXPOSE 8080

ENTRYPOINT ["php", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]