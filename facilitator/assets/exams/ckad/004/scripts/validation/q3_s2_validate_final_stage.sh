#!/bin/bash

# Validate the final (last FROM) stage uses an alpine base

DOCKERFILE="/opt/course/3/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

LAST_FROM=$(grep -iE '^FROM ' "$DOCKERFILE" | tail -1)

if echo "$LAST_FROM" | grep -qi 'alpine'; then
    echo "Success: final stage is alpine-based ($LAST_FROM)"
    exit 0
else
    echo "Error: final stage is not alpine-based (got: $LAST_FROM)"
    exit 1
fi
