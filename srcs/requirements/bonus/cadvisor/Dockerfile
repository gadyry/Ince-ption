FROM alpine:3.22

RUN apk add --no-cache wget && \
    wget -q https://github.com/google/cadvisor/releases/download/v0.47.2/cadvisor-v0.47.2-linux-amd64 -O /usr/local/bin/cadvisor && \
    chmod +x /usr/local/bin/cadvisor

EXPOSE 8080

ENTRYPOINT ["cadvisor", "--port=8080"]