FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx openssl && rm -rf /var/lib/apt/lists/*

EXPOSE 443

COPY conf/nginx.conf /etc/nginx/nginx.conf.template

COPY tools/nginxscript.sh /usr/local/bin/nginxscript.sh

RUN chmod +x /usr/local/bin/nginxscript.sh

ENTRYPOINT ["nginxscript.sh"]
