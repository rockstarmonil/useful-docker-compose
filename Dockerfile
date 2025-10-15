# PHP 8.3 CLI with Composer and required extensions for Laravel
FROM php:8.3-cli

# Install system dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git unzip libzip-dev libpng-dev libonig-dev libxml2-dev \
        libicu-dev zlib1g-dev curl \
    && docker-php-ext-install \
        pdo \
        pdo_mysql \
        zip \
        mbstring \
        intl \
        pcntl \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
ENV COMPOSER_ALLOW_SUPERUSER=1
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Create app directory
WORKDIR /var/www/html

# Copy entrypoint script
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Default port for Laravel artisan serve
EXPOSE 8000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
