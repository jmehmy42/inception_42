#!/bin/sh

set -eu

sed "s/__WP_PORT__/${WP_PORT}/g" \
    /etc/nginx/nginx.conf.template \
    > /etc/nginx/sites-enabled/default

exec nginx -g 'daemon off;'
