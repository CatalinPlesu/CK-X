#!/bin/bash

# Validate that the Dockerfile in /opt/course/1 sets a non-root USER

DOCKERFILE="/opt/course/1/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

if grep -qiE '^[[:space:]]*USER[[:space:]]' "$DOCKERFILE"; then
    echo "Success: Dockerfile sets a USER directive"
    exit 0
else
    echo "Error: Dockerfile has no USER directive (the container would run as root)"
    exit 1
fi
