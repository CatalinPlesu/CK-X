#!/bin/bash

# Validate the configMapGenerator block contains the literal APP_ENV=production

KFILE="/opt/course/3/kustomization.yaml"

if [ ! -f "$KFILE" ]; then
    echo "Error: kustomization.yaml not found at $KFILE"
    exit 1
fi

# Extract the configMapGenerator block: from its key line up to the next
# top-level key (a line starting with a letter)
BLOCK=$(sed -n '/^configMapGenerator:/,/^[A-Za-z]/p' "$KFILE")

if printf '%s\n' "$BLOCK" | grep -q 'APP_ENV=production'; then
    echo "Success: configMapGenerator contains the literal APP_ENV=production"
    exit 0
else
    echo "Error: no APP_ENV=production literal inside the configMapGenerator block"
    exit 1
fi
