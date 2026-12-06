#!/bin/sh

set -eu

DB_ROOT=$(cat /run/secrets/db_root_password)
DB_PASS=$(cat /run/secrets/db_password)

mkdir -p /var/lib/mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql /run/mysqld

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB system tables..."

    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

if [ ! -d "/var/lib/mysql/${DB_NAME}" ]; then
    echo "Creating database and users..."

    mariadbd --user=mysql --datadir=/var/lib/mysql --bootstrap << EOF
FLUSH PRIVILEGES;

CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;

CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';

ALTER USER '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';

GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';

ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT}';

FLUSH PRIVILEGES;
EOF

else
    echo "Database ${DB_NAME} already exists."
fi

echo "Starting MariaDB..."

exec mariadbd --user=mysql --datadir=/var/lib/mysql --port="${DB_PORT}"
