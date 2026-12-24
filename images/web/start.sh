#!/bin/bash
set -e

echo "Starting services..."

FRAMEWORK_COUNT=0
for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3; do
    if [ "${!flag}" = "true" ]; then
        FRAMEWORK_COUNT=$((FRAMEWORK_COUNT + 1))
    fi
done

if [ "$FRAMEWORK_COUNT" -gt 1 ]; then
    echo "ERROR: Only one framework can be selected at a time." >&2
    exit 1
fi

FRAMEWORK=""
FRAMEWORK_PACKAGE=""
FRAMEWORK_VERSION=""
DOC_ROOT="/var/www/html"

for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3; do
    if [ "${!flag}" = "true" ]; then
        FRAMEWORK="$flag"
        case "$flag" in
            LARAVEL11) FRAMEWORK_PACKAGE="laravel/laravel" ; FRAMEWORK_VERSION="${LARAVEL11_VERSION}" ; DOC_ROOT="/var/www/html/public" ;;
            LARAVEL12) FRAMEWORK_PACKAGE="laravel/laravel" ; FRAMEWORK_VERSION="${LARAVEL12_VERSION}" ; DOC_ROOT="/var/www/html/public" ;;
            LARAVEL13) FRAMEWORK_PACKAGE="laravel/laravel" ; FRAMEWORK_VERSION="${LARAVEL13_VERSION}" ; DOC_ROOT="/var/www/html/public" ;;
            YII2)      FRAMEWORK_PACKAGE="yiisoft/yii2-app-basic" ; FRAMEWORK_VERSION="${YII2_VERSION}" ; DOC_ROOT="/var/www/html/web" ;;
            YII3)      FRAMEWORK_PACKAGE="yiisoft/app" ; FRAMEWORK_VERSION="${YII3_VERSION}" ; DOC_ROOT="/var/www/html/public" ;;
        esac
        break
    fi
done

sed -i "s|DocumentRoot /var/www/html.*|DocumentRoot ${DOC_ROOT}|g" /etc/apache2/sites-available/000-default.conf

mkdir -p /var/www/html

TARGET_UID=$(stat -c '%u' /var/www/html)
TARGET_GID=$(stat -c '%g' /var/www/html)

if [ "$TARGET_UID" -eq 0 ]; then
    usermod -o -u 0 -g 0 "$SSH_USER" 2>/dev/null || true
    export APACHE_RUN_USER=www-data
    export APACHE_RUN_GROUP=www-data
else
    # Docker Desktop / Linux с обычным UID
    groupmod -o -g "$TARGET_GID" "$SSH_USER" 2>/dev/null || true
    usermod -o -u "$TARGET_UID" -g "$TARGET_GID" "$SSH_USER" 2>/dev/null || true
    export APACHE_RUN_USER="$SSH_USER"
    export APACHE_RUN_GROUP="$SSH_USER"
fi

if [ -z "$(ls -A /var/www/html 2>/dev/null)" ]; then
    if [ -n "$FRAMEWORK_PACKAGE" ]; then
        PACKAGE="$FRAMEWORK_PACKAGE"
        if [ -n "$FRAMEWORK_VERSION" ]; then
            PACKAGE="${PACKAGE}:${FRAMEWORK_VERSION}"
        fi
        su - "$SSH_USER" -c "/usr/bin/composer create-project --prefer-dist --no-interaction ${PACKAGE} /var/www/html"
    else
        echo '<?php phpinfo(); ?>' > /var/www/html/index.php
        chown "$TARGET_UID:$TARGET_GID" /var/www/html/index.php
    fi
fi

find /var/www/html -type d -exec chmod 755 {} +
find /var/www/html -type f -exec chmod 644 {} +

for writable_dir in /var/www/html/runtime /var/www/html/web/assets /var/www/html/storage /var/www/html/bootstrap/cache; do
    if [ -d "$writable_dir" ]; then
        if [ "$TARGET_UID" -eq 0 ]; then
            # В rootless Podman даём права 777 только на папки кэша/логов, чтобы www-data мог туда писать
            chmod -R 777 "$writable_dir"
        else
            chmod -R 775 "$writable_dir"
        fi
    fi
done

ssh-keygen -A
mkdir -p /run/sshd
/usr/sbin/sshd

exec apache2-foreground
