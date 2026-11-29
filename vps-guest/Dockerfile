FROM node:24-bookworm-slim AS node-runtime
FROM composer:2 AS composer-runtime

FROM debian:bookworm-slim AS debian
COPY install-ssh.sh /usr/local/bin/install-ssh
RUN /bin/sh /usr/local/bin/install-ssh
COPY entrypoint.sh /usr/local/bin/vps-entrypoint
ENTRYPOINT ["/bin/sh", "/usr/local/bin/vps-entrypoint"]

FROM ubuntu:24.04 AS ubuntu
COPY install-ssh.sh /usr/local/bin/install-ssh
RUN /bin/sh /usr/local/bin/install-ssh
COPY entrypoint.sh /usr/local/bin/vps-entrypoint
ENTRYPOINT ["/bin/sh", "/usr/local/bin/vps-entrypoint"]

FROM debian AS node
COPY --from=node-runtime /usr/local/ /usr/local/
ENV VPS_WEB_STACK=node

FROM debian AS nginx
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nginx \
  && rm -rf /var/lib/apt/lists/*
COPY site.conf /etc/nginx/sites-available/default
ENV VPS_WEB_STACK=nginx

FROM nginx AS php
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends php8.2-fpm \
  && rm -rf /var/lib/apt/lists/* && mkdir -p /run/php
COPY php.conf /etc/nginx/sites-available/default
ENV VPS_WEB_STACK=php VPS_PHP_FPM=/usr/sbin/php-fpm8.2

FROM ubuntu AS laravel
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nginx php8.3-fpm php8.3-cli php8.3-mbstring php8.3-xml \
  php8.3-curl php8.3-zip php8.3-mysql php8.3-sqlite3 php8.3-bcmath git unzip \
  && rm -rf /var/lib/apt/lists/* && mkdir -p /srv/www/public /run/php
COPY --from=composer-runtime /usr/bin/composer /usr/local/bin/composer
COPY laravel.conf /etc/nginx/sites-available/default
ENV VPS_WEB_STACK=php VPS_PHP_FPM=/usr/sbin/php-fpm8.3

FROM nginx AS default
