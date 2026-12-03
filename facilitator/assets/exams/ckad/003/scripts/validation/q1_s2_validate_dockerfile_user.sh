#!/bin/bash

# Validate that the Dockerfile sets a non-root USER

DOCKERFILE="/opt/course/1/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

if grep -qiE '^USER ' "$DOCKERFILE"; then
    echo "Success: Dockerfile sets a USER directive"
    exit 0
else
    echo "Error: Dockerfile does not set a USER directive"
    exit 1
fi
