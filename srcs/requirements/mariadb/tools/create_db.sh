#!/bin/sh

set -eu

DB_ROOT=$(cat /run/secrets/db_root_password)
DB_PASS=$(cat /run/secrets/db_password)

mkdir -p /run/mysqld /run/mysqld
chown -R mysql:mysql /var/lib/mysql /run/mysqld

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB system tables..."

    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

echo "Starting temporary MariaDB server..."

mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &
pid="$!"

echo "Waiting for MariaDB..."

attempt=0
max_attempts=10

until timeout 1 mariadb-admin -u root -p"${DB_ROOT}" ping --silent; do

    attempt=$((attempt + 1))

    if [ "$attempt" -ge "$max_attempts" ]; then
        echo "Error: MariaDB is unavailable." >&2
        exit 1
    fi
    sleep 1
done

echo "Checking database..."

if mariadb -u root -p"${DB_ROOT}" -e "USE \`${DB_NAME}\`;" 2>/dev/null; then
	echo "Database ${DB_NAME} already exists."
else
	echo "Creating database and user..."

	mariadb -u root -p"${DB_ROOT}" << EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;

CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';

ALTER USER '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';

GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';

ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT}';

FLUSH PRIVILEGES;
EOF
fi

echo "Stopping temporary MariaDB server..."

mariadb-admin -u root -p"${DB_ROOT}" shutdown

wait "$pid"

echo "Starting MariaDB..."

exec mariadbd --user=mysql --datadir=/var/lib/mysql --port="${DB_PORT}"
