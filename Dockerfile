FROM php:8.4-apache

# curl, mbstring and xml are already built in; pcntl lets queue workers
# finish the job in progress when the container stops
RUN apt-get update \
 && apt-get install -y --no-install-recommends libzip-dev unzip \
 && docker-php-ext-install pdo_mysql zip pcntl opcache \
 && rm -rf /var/lib/apt/lists/* \
 && cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

COPY docker/php.ini "$PHP_INI_DIR/conf.d/compass.ini"
COPY docker/apache.conf /etc/apache2/sites-available/000-default.conf
RUN sed -i 's/^Listen 80$//' /etc/apache2/ports.conf

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/compass

# Dependencies first, so editing the code doesn't reinstall them
COPY compass/composer.json compass/composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --no-interaction --prefer-dist \
 && rm -rf /root/.composer /root/.cache

COPY compass/ ./
RUN composer dump-autoload --optimize --no-dev \
 && mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs /data \
 && chown -R www-data:www-data storage bootstrap/cache /data

ENV STORAGE_DIR=/data/ \
    LOG_CHANNEL=stderr \
    LOG_LEVEL=info

# The location data. Mount a volume here.
VOLUME /data

USER www-data
EXPOSE 8080
CMD ["apache2-foreground"]
