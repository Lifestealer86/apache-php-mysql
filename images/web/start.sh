#!/bin/bash

echo "starting services ..."

FRAMEWORK_COUNT=0
for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3 VUE REACT ANGULAR; do
    if [ "${!flag}" = "true" ]; then
        FRAMEWORK_COUNT=$((FRAMEWORK_COUNT + 1))
    fi
done

if [ "$FRAMEWORK_COUNT" -gt 1 ]; then
    echo "ERROR: Only one framework can be selected at a time." >&2
    echo "       Frameworks enabled: $FRAMEWORK_COUNT" >&2
    echo "       Enable only one of: LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3 VUE REACT ANGULAR" >&2
    exit 1
fi

FRAMEWORK=""
FRAMEWORK_PACKAGE=""
FRAMEWORK_VERSION=""
for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3; do
    if [ "${!flag}" = "true" ]; then
        FRAMEWORK="$flag"
        case "$flag" in
            LARAVEL11) FRAMEWORK_PACKAGE="laravel/laravel" ; FRAMEWORK_VERSION="${LARAVEL11_VERSION}" ;;
            LARAVEL12) FRAMEWORK_PACKAGE="laravel/laravel" ; FRAMEWORK_VERSION="${LARAVEL12_VERSION}" ;;
            LARAVEL13) FRAMEWORK_PACKAGE="laravel/laravel" ; FRAMEWORK_VERSION="${LARAVEL13_VERSION}" ;;
            YII2)      FRAMEWORK_PACKAGE="yiisoft/yii2-app-basic" ; FRAMEWORK_VERSION="${YII2_VERSION}" ;;
            YII3)      FRAMEWORK_PACKAGE="yiisoft/app" ; FRAMEWORK_VERSION="${YII3_VERSION}" ;;
        esac
        break
    fi
done

chown -R $SSH_USER:$SSH_USER /var/www/html
chmod 777 -R /var/www/html

if [ -z "$(ls -A /var/www/html 2>/dev/null)" ]; then
    if [ -n "$FRAMEWORK_PACKAGE" ]; then
        PACKAGE="$FRAMEWORK_PACKAGE"
        if [ -n "$FRAMEWORK_VERSION" ]; then
            PACKAGE="${PACKAGE}:${FRAMEWORK_VERSION}"
        fi
        su - "$SSH_USER" -c "/usr/bin/composer create-project --prefer-dist --no-interaction ${PACKAGE} /var/www/html"
    else
        echo '<?php phpinfo(); ?>' > /var/www/html/index.php
    fi
    chown -R $SSH_USER:$SSH_USER /var/www/html
    chmod 777 -R /var/www/html
fi

service ssh start
apache2-foreground

echo "...done!"
