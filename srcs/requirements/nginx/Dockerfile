FROM alpine:3.22

RUN apk add --no-cache nginx openssl

COPY    --chmod=644 conf/engineX.conf /etc/nginx/http.d/default.conf

COPY    --chmod=755 tools/engineX.sh /usr/local/bin/

EXPOSE 443

ENTRYPOINT ["engineX.sh"]