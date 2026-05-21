FROM alpine:3.22

RUN apk add --no-cache php83 \
    php83-phar \
	php83-tokenizer \
    php83-fpm \
    php83-mysqli \
    php83-json \
    php83-curl \
    php83-dom \
    php83-mbstring \
    php83-xml \
    php83-zip \
    php83-openssl \
    mariadb-client \
    netcat-openbsd \
    wget tar

RUN mkdir -p /var/www/html

COPY --chmod=755 tools/wp_setup.sh /usr/local/bin/

EXPOSE  9000

WORKDIR /var/www/html

ENTRYPOINT ["wp_setup.sh"]