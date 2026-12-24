FROM php:8.4-apache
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
ARG VUE
ARG REACT
ARG ANGULAR

RUN /bin/bash -c 'FRAMEWORK_COUNT=0; \
    for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3 VUE REACT ANGULAR; do \
        if [ "${!flag}" = "true" ]; then FRAMEWORK_COUNT=$((FRAMEWORK_COUNT + 1)); fi; \
    done; \
    if [ "$FRAMEWORK_COUNT" -gt 1 ]; then \
        echo "ERROR: Only one framework can be selected at a time." >&2; \
        echo "       Frameworks enabled: $FRAMEWORK_COUNT" >&2; \
        echo "       Enable only one of: LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3 VUE REACT ANGULAR" >&2; \
        exit 1; \
    fi'

RUN apt-get update && apt-get install -y \
    build-essential \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libwebp-dev libjpeg62-turbo-dev libpng-dev libxpm-dev \
    libfreetype6 \
    libfreetype6-dev \
    locales \
    zip \
    jpegoptim optipng pngquant gifsicle \
    vim \
    unzip \
    git \
    curl

RUN docker-php-ext-install pdo_mysql zip exif pcntl mysqli gd

RUN apt-get -y install --fix-missing openssh-server

RUN useradd -m -s /bin/bash -p $(openssl passwd -1 $SSH_PASS) $SSH_USER
RUN usermod -g $SSH_USER $SSH_USER
RUN usermod -aG sudo $SSH_USER
RUN chown -R $SSH_USER.$SSH_USER /var/www
RUN echo "cd /var/www">>/home/$SSH_USER/.bashrc

RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer

RUN curl -fsSL https://deb.nodesource.com/setup_current.x | bash - && apt-get install -y nodejs

RUN if [ "${VUE}" = "true" ]; then npm install -g @vue/cli; fi

RUN if [ "${REACT}" = "true" ]; then npm install -g create-react-app && \
                                su - $SSH_USER -c "create-react-app react-project" && \
                                cp -a -T /home/${SSH_USER}/react-project /var/www/react-project; fi

RUN if [ "${ANGULAR}" = "true" ]; then npm install -g @angular/cli && \
                                su - $SSH_USER -c "ng new angular-project" && \
                                cp -a -T /home/${SSH_USER}/angular-project /var/www/angular-project; fi

RUN apt-get clean && rm -rf /var/lib/apt/lists/*

COPY start.sh /usr/local/bin/start.sh
COPY sshd_config /etc/ssh/sshd_config

RUN tmp="$(mktemp)" && tr -d '\r' < /usr/local/bin/start.sh > "$tmp" && mv "$tmp" /usr/local/bin/start.sh && \
    tmp="$(mktemp)" && tr -d '\r' < /etc/ssh/sshd_config > "$tmp" && mv "$tmp" /etc/ssh/sshd_config

RUN a2enmod rewrite

ENTRYPOINT ["/bin/sh", "-c", "tmp=\"$(mktemp)\"; tr -d '\r' < /usr/local/bin/start.sh > \"$tmp\" && cp \"$tmp\" /usr/local/bin/start.sh && rm -f \"$tmp\"; tmp=\"$(mktemp)\"; tr -d '\r' < /etc/ssh/sshd_config > \"$tmp\" && cp \"$tmp\" /etc/ssh/sshd_config 2>/dev/null && rm -f \"$tmp\" || true; chmod 777 /usr/local/bin/start.sh; exec /usr/local/bin/start.sh"]
