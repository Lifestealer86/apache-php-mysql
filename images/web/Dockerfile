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

# Validate that no more than one framework is selected at build time.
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

# Install dependencies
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

# Install extensions
RUN docker-php-ext-install pdo_mysql zip exif pcntl mysqli gd

#Install ssh
RUN apt-get -y install --fix-missing openssh-server


#Add user
RUN useradd -m -s /bin/bash -p $(openssl passwd -1 $SSH_PASS) $SSH_USER
RUN usermod -g $SSH_USER $SSH_USER
RUN usermod -aG sudo $SSH_USER
RUN chown -R $SSH_USER.$SSH_USER /var/www
RUN echo "cd /var/www">>/home/$SSH_USER/.bashrc

#Install Composer
# INSTALL COMPOSER
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer

# Helper: install a composer project into /var/www/<dir> when the flag is "true".
# VERSION, if non-empty, is passed as a composer version constraint (e.g. "11.*").
# Empty version installs the latest stable release — that way the image always
# gets current framework versions without touching the Dockerfile.
ARG INSTALL_FRAMEWORK=/usr/local/bin/install-framework.sh
COPY install-framework.sh $INSTALL_FRAMEWORK
RUN tr -d '\r' < $INSTALL_FRAMEWORK > "$(mktemp)" && mv "$(mktemp)" $INSTALL_FRAMEWORK && chmod 755 $INSTALL_FRAMEWORK

# Laravel 11 / 12 / 13
RUN if [ "${LARAVEL11}" = "true" ]; then $INSTALL_FRAMEWORK laravel/laravel /var/www/laravel11 "${LARAVEL11_VERSION}" $SSH_USER; fi
RUN if [ "${LARAVEL12}" = "true" ]; then $INSTALL_FRAMEWORK laravel/laravel /var/www/laravel12 "${LARAVEL12_VERSION}" $SSH_USER; fi
RUN if [ "${LARAVEL13}" = "true" ]; then $INSTALL_FRAMEWORK laravel/laravel /var/www/laravel13 "${LARAVEL13_VERSION}" $SSH_USER; fi

# Yii2 / Yii3
RUN if [ "${YII2}" = "true" ]; then $INSTALL_FRAMEWORK yiisoft/yii2-app-basic /var/www/yii2 "${YII2_VERSION}" $SSH_USER; fi
RUN if [ "${YII3}" = "true" ]; then $INSTALL_FRAMEWORK yiisoft/app /var/www/yi3 "${YII3_VERSION}" $SSH_USER; fi

#Install node
RUN curl -fsSL https://deb.nodesource.com/setup_current.x | bash - && apt-get install -y nodejs

#install Vue
RUN if [ "${VUE}" = "true" ]; then npm install -g @vue/cli; fi

#install React
RUN if [ "${REACT}" = "true" ]; then npm install -g create-react-app && \
                                su - $SSH_USER -c "create-react-app react-project" && \
                                cp -a -T /home/${SSH_USER}/react-project /var/www/react-project; fi

#install Angular
RUN if [ "${ANGULAR}" = "true" ]; then npm install -g @angular/cli && \
                                su - $SSH_USER -c "ng new angular-project" && \
                                cp -a -T /home/${SSH_USER}/angular-project /var/www/angular-project; fi

# Clear cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Copy scripts/config into the image as a fallback.
# (docker-compose bind-mounts them, but on some setups the mount can fail)
COPY start.sh /usr/local/bin/start.sh
COPY sshd_config /etc/ssh/sshd_config

# If these files were created on Windows, they may contain CRLF (`\r\n`).
# Docker bind-mount preserves bytes, and CRLF in the shebang breaks execution.
RUN tmp="$(mktemp)" && tr -d '\r' < /usr/local/bin/start.sh > "$tmp" && mv "$tmp" /usr/local/bin/start.sh && \
    tmp="$(mktemp)" && tr -d '\r' < /etc/ssh/sshd_config > "$tmp" && mv "$tmp" /etc/ssh/sshd_config

#Apache configure
RUN a2enmod rewrite

# Normalize (in case bind-mount reintroduced CRLF), make executable, then run.
ENTRYPOINT ["/bin/sh", "-c", "tmp=\"$(mktemp)\"; tr -d '\r' < /usr/local/bin/start.sh > \"$tmp\" && cp \"$tmp\" /usr/local/bin/start.sh && rm -f \"$tmp\"; tmp=\"$(mktemp)\"; tr -d '\r' < /etc/ssh/sshd_config > \"$tmp\" && cp \"$tmp\" /etc/ssh/sshd_config 2>/dev/null && rm -f \"$tmp\" || true; chmod 777 /usr/local/bin/start.sh; exec /usr/local/bin/start.sh"]