FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates php8.2 php8.2-fpm php8.2-mysql php8.2-curl \
    php8.2-gd php8.2-mbstring php8.2-xml php8.2-zip curl \
    mariadb-client wget && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp

RUN curl -fsSl https://wordpress.org/wordpress-7.1.tar.gz \
    -o /tmp/wordpress.tar.gz && \
    tar -xzf /tmp/wordpress.tar.gz  -C /tmp && \
    mkdir -p /var/www && \
    mv /tmp/wordpress /var/www/wordpress && \
    rm -f /tmp/wordpress.tar.gz

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf

COPY tools/wp-config-create.sh /usr/local/bin/wp-config-create.sh

RUN chmod +x /usr/local/bin/wp-config-create.sh

EXPOSE 9000

ENTRYPOINT ["wp-config-create.sh"]
