FROM alpine:3.22

RUN apk add --no-cache nginx \
    && mkdir -p /var/www/html

COPY --chmod=644 conf/index.html /var/www/html/
COPY --chmod=644 conf/nginx.conf /etc/nginx/http.d/default.conf

EXPOSE 80

ENTRYPOINT ["nginx", "-g", "daemon off;"]