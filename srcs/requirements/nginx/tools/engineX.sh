#!/bin/sh

set -e

SSL_DIR="/etc/nginx/ssl"
KEY_FILE="${SSL_DIR}/nginx.key"
CRT_FILE="${SSL_DIR}/nginx.crt"

mkdir -p "${SSL_DIR}"

#  Generate SSL certificate
if [ ! -f "${KEY_FILE}" ] || [ ! -f "${CRT_FILE}" ]; then
	echo "[NGINX] Generating self-signed TLS certificate..."


	openssl req -x509 -nodes -days 365 \
		-newkey rsa:2048 \
		-keyout "${KEY_FILE}" \
		-out "${CRT_FILE}" \
		-subj "/C=MA/ST=KH/L=Kouribga/O=42/OU=1337/CN=ael-gady.42.fr"

	chmod 600 "${KEY_FILE}"
	chmod 644 "${CRT_FILE}"

	echo "[NGINX] Certificate created successfully."
fi

if [ ! -f /etc/nginx/http.d/default.conf ]; then
	echo "Nginx config missing at /etc/nginx/http.d/default.conf!"
	exit 1
fi

# 'daemon off;' keeps nginx attached to stdout/stderr (required for Docker)
echo "[NGINX] Starting nginx..."
exec nginx -g "daemon off;"
