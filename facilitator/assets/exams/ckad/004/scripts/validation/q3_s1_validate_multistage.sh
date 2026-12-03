#!/bin/bash

# Validate the repaired Dockerfile is multi-stage

DOCKERFILE="/opt/course/3/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

FROM_COUNT=$(grep -ciE '^FROM ' "$DOCKERFILE")

if [ "$FROM_COUNT" -ge 2 ]; then
    echo "Success: Dockerfile has $FROM_COUNT FROM stages (multi-stage build)"
    exit 0
else
    echo "Error: Dockerfile still has only $FROM_COUNT FROM stage(s)"
    exit 1
fi
