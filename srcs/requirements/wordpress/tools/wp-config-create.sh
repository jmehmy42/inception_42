#!/bin/sh

set -eu

DB_PASS=$(cat /run/secrets/db_password)
WP_ADMIN_PASS=$(cat /run/secrets/wp_admin_password)
WP_USER_PASS=$(cat /run/secrets/wp_user_password)

echo "Configuring WordPress..."

if [ ! -f /var/www/html/wp-config.php ]; then

    if [ ! -f /var/www/html/wp-config-sample.php ]; then
        echo "Installing WordPress files..."
        cp -a /var/www/wordpress/. /var/www/html/
    fi

    cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php

    sed -i "s|database_name_here|${DB_NAME}|" /var/www/html/wp-config.php
    sed -i "s|username_here|${DB_USER}|" /var/www/html/wp-config.php
    sed -i "s|password_here|${DB_PASS}|" /var/www/html/wp-config.php
    sed -i "s|localhost|${DB_HOST}:${DB_PORT}|" /var/www/html/wp-config.php

    wp config set WP_HOME "https://${DOMAIN_NAME}" --path=/var/www/html --allow-root
    wp config set WP_SITEURL "https://${DOMAIN_NAME}" --path=/var/www/html --allow-root
    wp config shuffle-salts --path=/var/www/html --allow-root

fi

wp config set DB_HOST "${DB_HOST}:${DB_PORT}" --path=/var/www/html --allow-root

echo "Waiting for MariaDB..."

attempt=0
max_attempts=10

until mariadb \
    -h "${DB_HOST}" \
    -P "${DB_PORT}" \
    -u"${DB_USER}" \
    -p"${DB_PASS}" \
    --connect-timeout=2 \
    "${DB_NAME}" \
    -e "SELECT 1;" >/dev/null 2>&1
do
   attempt=$((attempt + 1))

    if [ "$attempt" -ge "$max_attempts" ]; then
        echo "Error: MariaDB is not available." >&2
        exit 1
    fi
    sleep 2
done

echo "MariaDB is ready."

if ! wp core is-installed --path=/var/www/html --allow-root; then

    echo "Installing WordPress..."

    wp core install \
        --path=/var/www/html \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASS}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root

    echo "WordPress installation complete."

    echo "Creating second WordPress user..."

    wp user create alex alex@student.42lisboa.com \
        --role=subscriber \
        --user_pass="${WP_USER_PASS}" \
        --path=/var/www/html \
        --allow-root

    echo "Second WordPress user created."

else

    echo "WordPress is already installed."

fi

chown -R www-data:www-data /var/www/html

echo "WordPress configuration complete."

echo "Starting PHP-FPM..."

exec php-fpm8.2 -F
