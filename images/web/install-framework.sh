#!/bin/bash
set -e

PACKAGE="$1"
TARGET="$2"
VERSION="$3"
USER="$4"

if [ -n "$VERSION" ]; then
    PACKAGE="${PACKAGE}:${VERSION}"
fi

su - "$USER" -c "composer create-project --prefer-dist --no-interaction ${PACKAGE} ${TARGET}"
