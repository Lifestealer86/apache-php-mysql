#!/bin/bash
#
# Installs a composer project into a directory under /var/www.
#
# Usage: install-framework.sh <composer-package> <target-dir> [version-constraint] <ssh-user>
#
# version-constraint examples: "11.*", "2.0.*". Empty = latest stable,
# so the image always gets the current framework version without a Dockerfile change.
set -e

PACKAGE="$1"
TARGET="$2"
VERSION="$3"
USER="$4"

if [ -n "$VERSION" ]; then
    PACKAGE="${PACKAGE}:${VERSION}"
fi

su - "$USER" -c "composer create-project --prefer-dist --no-interaction ${PACKAGE} ${TARGET}"
