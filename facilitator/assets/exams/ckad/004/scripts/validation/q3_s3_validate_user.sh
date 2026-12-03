#!/bin/bash

# Validate the repaired Dockerfile sets a non-root USER

DOCKERFILE="/opt/course/3/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

if ! grep -qiE '^USER ' "$DOCKERFILE"; then
    echo "Error: Dockerfile does not set a USER directive"
    exit 1
fi

USER_VAL=$(grep -iE '^USER ' "$DOCKERFILE" | tail -1 | awk '{print $2}')
if [ -z "$USER_VAL" ] || [ "$USER_VAL" = "root" ] || [ "$USER_VAL" = "0" ]; then
    echo "Error: USER is set to $USER_VAL (must be a non-root user)"
    exit 1
fi

echo "Success: Dockerfile runs as non-root user $USER_VAL"
exit 0
