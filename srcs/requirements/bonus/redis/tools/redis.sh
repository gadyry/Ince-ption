#!/bin/sh
set -e
sed -i 's/^bind 127.0.0.1/#bind 127.0.0.1/' /etc/redis.conf 2>/dev/null || true
sed -i 's/^protected-mode yes/protected-mode no/' /etc/redis.conf 2>/dev/null || true
echo "maxmemory 256mb" >> /etc/redis.conf
echo "maxmemory-policy allkeys-lru" >> /etc/redis.conf
exec redis-server /etc/redis.conf
