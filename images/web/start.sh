#!/bin/bash

echo "starting services ..."

# Validate that no more than one framework is selected.
FRAMEWORK_COUNT=0
for flag in LARAVEL11 LARAVEL12 LARAVEL13 YII2 YII3 VUE REACT ANGULAR; do
    if [ "${!flag}" = "true" ]; then
        FRAMEWORK_COUNT=$((FRAMEWORK_COUNT + 1))
    fi
done

if [ "$FRAMEWORK_COUNT" -gt 1 ]; then
    echo "ERROR: Only one framework can be selected at a time." >&2
    echo "       Frameworks enabled: $FRAMEWORK_COUNT" >&2
    echo "       Set only one of LARAVEL11, LARAVEL12, LARAVEL13, YII2, YII3, VUE, REACT, ANGULAR to 'true'." >&2
    exit 1
fi

chmod 777 -R /var/www/html
service ssh start
apache2-foreground

echo "...done!"