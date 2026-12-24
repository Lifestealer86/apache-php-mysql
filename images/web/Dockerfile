FROM docker.io/library/php:8.4-apache

ARG SSH_PASS=password
ARG SSH_USER=login
ARG LARAVEL11
ARG LARAVEL11_VERSION
ARG LARAVEL12
ARG LARAVEL12_VERSION
ARG LARAVEL13
ARG LARAVEL13_VERSION
ARG YII2
ARG YII2_VERSION
ARG YII3
ARG YII3_VERSION

RUN /bin/bash -c 'FRAMEWORK_COUNT=0; \
    for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3; do \
        if [ "${!flag}" = "true" ]; then FRAMEWORK_COUNT=$((FRAMEWORK_COUNT + 1)); fi; \
    done; \
    if [ "$FRAMEWORK_COUNT" -gt 1 ]; then \
        echo "ERROR: Only one framework can be selected at a time." >&2; \
        echo "       Frameworks enabled: $FRAMEWORK_COUNT" >&2; \
        echo "       Enable only one of: LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3" >&2; \
        exit 1; \
    fi'

RUN apt-get update && apt-get install -y \
    build-essential \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libwebp-dev \
    libxpm-dev \
    libfreetype6-dev \
    locales \
    zip \
    jpegoptim optipng pngquant gifsicle \
    vim \
    unzip \
    git \
    curl \
    sudo \
    openssh-server \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install pdo_mysql zip exif pcntl mysqli gd \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /run/sshd && chmod 0755 /run/sshd

RUN useradd -m -s /bin/bash -p "$(openssl passwd -1 "$SSH_PASS")" "$SSH_USER" \
    && usermod -aG sudo "$SSH_USER" \
    && echo "$SSH_USER ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers \
    && chown -R "$SSH_USER:$SSH_USER" /var/www \
    && echo "cd /var/www/html" >> "/home/$SSH_USER/.bashrc"


COPY --from=docker.io/library/composer:2 /usr/bin/composer /usr/bin/composer

COPY start.sh /usr/local/bin/start.sh
COPY sshd_config /etc/ssh/sshd_config

RUN sed -i 's/\r$//' /usr/local/bin/start.sh /etc/ssh/sshd_config \
    && chmod +x /usr/local/bin/start.sh

RUN a2enmod rewrite \
    && sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

ENTRYPOINT ["/bin/bash", "-c", "tr -d '\\r' < /usr/local/bin/start.sh > /tmp/start.sh && chmod +x /tmp/start.sh && exec /tmp/start.sh"]
