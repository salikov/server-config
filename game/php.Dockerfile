FROM php:8.5-fpm

# Если 8.5 ещё недоступен в вашем реестре — переключите на php:8.4-fpm.
# (Laravel 13 требует PHP 8.4+.)

ARG USER_ID=1000
ARG GROUP_ID=1000
ARG USERNAME=promogame

# OPcache встроен в PHP 8.5; собирать его через docker-php-ext-install нельзя.
# Системные пакеты + инструменты сборки расширений
RUN apt-get update && apt-get install -y --no-install-recommends \
        git curl zip unzip default-mysql-client \
        libonig-dev libxml2-dev libzip-dev libicu-dev \
        librabbitmq-dev \
        libfcgi-bin \
        $PHPIZE_DEPS \
    && command -v mysqldump \
    && docker-php-ext-install -j"$(nproc)" pdo_mysql mbstring exif pcntl bcmath xml zip sockets intl \
    && pecl install redis amqp \
    && docker-php-ext-enable redis amqp \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Пользователь с UID/GID хоста, чтобы права на примонтированный код совпадали с хостом
RUN groupadd -g ${GROUP_ID} ${USERNAME} \
    && useradd -u ${USER_ID} -g ${USERNAME} -m -s /bin/bash ${USERNAME} \
    && mkdir -p /var/www/html \
    && chown -R ${USERNAME}:${USERNAME} /var/www/html \
    && sed -i "s/^user = .*/user = ${USERNAME}/; s/^group = .*/group = ${USERNAME}/" /usr/local/etc/php-fpm.d/www.conf \
    && printf '\nping.path = /ping\nping.response = pong\n' >> /usr/local/etc/php-fpm.d/www.conf

USER ${USERNAME}
WORKDIR /var/www/html

EXPOSE 9000
CMD ["php-fpm"]
