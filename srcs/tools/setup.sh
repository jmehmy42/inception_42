#!/bin/sh
set -eu

PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SECRETS_DIR="${PROJECT_ROOT}/secrets"
ENV_FILE="${PROJECT_ROOT}/srcs/.env"

mkdir -p "$SECRETS_DIR"

generate_password() {
    if [ ! -f "$1" ]; then
        openssl rand -base64 16 | tr -dc 'A-Za-z0-9' > "$1"
        chmod 600 "$1"
        echo "Created $1"
    fi
}

generate_certificate() {
    CRT="$SECRETS_DIR/${DOMAIN_NAME}.crt"
    KEY="$SECRETS_DIR/${DOMAIN_NAME}.key"

    if [ ! -f "$CRT" ] || [ ! -f "$KEY" ]; then
        echo "Generating self‑signed SSL certificate for ${DOMAIN_NAME}..."

        openssl req -x509 -nodes -newkey rsa:2048 \
            -keyout "$KEY" \
            -out "$CRT" \
            -days 365 \
            -subj "/CN=${DOMAIN_NAME}" \
            -addext "subjectAltName=DNS:${DOMAIN_NAME}"

        chmod 600 "$KEY"
        chmod 644 "$CRT"

        echo "Created SSL certificate: $CRT"
        echo "Created SSL key: $KEY"
    fi
}

# Generate passwords
generate_password "$SECRETS_DIR/db_password.txt"
generate_password "$SECRETS_DIR/db_root_password.txt"
generate_password "$SECRETS_DIR/wp_admin_password.txt"
generate_password "$SECRETS_DIR/wp_user_password.txt"

# Create .env if missing
if [ ! -f "$ENV_FILE" ]; then
    cat > "$ENV_FILE" <<EOF_ENV
HOST_PORT=443
CONTAINER_PORT=443
WP_PORT=9000
DB_PORT=3306

DOMAIN_NAME=jmehmy.42.fr
DB_NAME=wordpress
DB_USER=wpuser
DATA_PATH=\${HOME}/data

WP_TITLE=Welcome to Inception
WP_ADMIN_USER=jmehmy
WP_ADMIN_EMAIL=jmehmy@student.42lisboa.com


EOF_ENV

    chmod 600 "$ENV_FILE"
    echo "Created $ENV_FILE"
fi

# Load DOMAIN_NAME from .env
DOMAIN_NAME="$(grep '^DOMAIN_NAME=' "$ENV_FILE" | cut -d '=' -f2)"

# Generate SSL certificate if missing
generate_certificate

echo "Setup complete."
