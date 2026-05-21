FROM alpine:3.22

RUN apk add --no-cache redis

COPY --chmod=755 tools/redis.sh /usr/local/bin/

EXPOSE 6379

ENTRYPOINT ["redis.sh"]