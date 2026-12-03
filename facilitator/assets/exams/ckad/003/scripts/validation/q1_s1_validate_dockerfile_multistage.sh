#!/bin/bash

# Validate that the Dockerfile in /opt/course/1 is multi-stage

DOCKERFILE="/opt/course/1/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

FROM_COUNT=$(grep -ciE '^FROM ' "$DOCKERFILE")

if [ "$FROM_COUNT" -ge 2 ]; then
    echo "Success: Dockerfile has $FROM_COUNT FROM stages (multi-stage build)"
    exit 0
else
    echo "Error: Dockerfile has only $FROM_COUNT FROM stage(s); a multi-stage build needs at least 2"
    exit 1
fi
