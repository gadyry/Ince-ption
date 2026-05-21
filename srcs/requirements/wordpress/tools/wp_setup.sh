#!/bin/sh

set -e

DB_PASSWORD=$(cat /run/secrets/db_password | tr -d '\n')
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password | tr -d '\n')
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password | tr -d '\n')

echo "[WP] Waiting for MariaDB..."
until nc -z mariadb 3306; do
	sleep 2
done
echo "[WP] MariaDB is ready."

cd /var/www/html


if [ ! -f /var/www/html/wp-config.php ]; then
	echo "[WP] WordPress not found. Downloading..."

	wget -q https://wordpress.org/latest.tar.gz -O /tmp/wp.tar.gz
	tar -xzf /tmp/wp.tar.gz -C /tmp/
	tar -xzf /tmp/wp.tar.gz --strip-components=1 -C /var/www/html/
	rm -rf /tmp/wordpress /tmp/wp.tar.gz

	echo "[WP] Downloading wp-cli..."
	wget -q https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp
	chmod +x /usr/local/bin/wp

	#  Create wp-config.php
	echo "[WP] Creating wp-config.php..."
	wp config create \
		--dbname="$DB_NAME" \
		--dbuser="$DB_USER" \
		--dbpass="$DB_PASSWORD" \
		--dbhost="$DB_HOST" \
		--allow-root \
		--path=/var/www/html

	wp config set WP_REDIS_HOST redis --type=constant --allow-root
	wp config set WP_REDIS_PORT 6379 --type=constant --raw --allow-root
	wp config set WP_CACHE true --type=constant --raw --allow-root

	wp core install \
		--url="https://ael-gady.42.fr" \
		--title="Inception" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL" \
		--skip-email \
		--allow-root \
		--path=/var/www/html

	#  Create second user
	wp user create "$WP_USER" "$WP_USER_EMAIL" \
		--role=author \
		--user_pass="$WP_USER_PASSWORD" \
		--allow-root \
		--path=/var/www/html

	wp plugin install redis-cache --activate --allow-root
	wp redis enable --allow-root

	chown -R nobody:nobody /var/www/html
	find /var/www/html -type d -exec chmod 755 {} \;
	find /var/www/html -type f -exec chmod 644 {} \;

	echo "[WP] Installation complete."
else
	echo "[WP] WordPress already exists."
fi

# PHP-FPM config 
sed -i 's|listen = 127.0.0.1:9000|listen = 0.0.0.0:9000|' /etc/php83/php-fpm.d/www.conf
sed -i 's|^user = .*|user = nobody|' /etc/php83/php-fpm.d/www.conf
sed -i 's|^group = .*|group = nobody|' /etc/php83/php-fpm.d/www.conf

mkdir -p /run/php

echo "[WP] Starting PHP-FPM..."
exec php-fpm83 -F