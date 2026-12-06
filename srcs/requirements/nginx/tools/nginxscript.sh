#!/bin/sh

set -eu

sed "s/__PHP_PORT__/${PHP_PORT}/g" \
    /etc/nginx/nginx.conf.template \
    > /etc/nginx/sites-enabled/default

exec nginx -g 'daemon off;'
