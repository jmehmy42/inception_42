#!/bin/sh

set -eu

sed -e "s/__WP_PORT__/${WP_PORT}/g" \
    -e "s/__CONTAINER_PORT__/${CONTAINER_PORT}/g" \
    /etc/nginx/nginx.conf.template \
    > /etc/nginx/sites-enabled/default

exec nginx -g 'daemon off;'
