#!/bin/bash

# Validate the ARG/ENV pair exists in the Dockerfile

DOCKERFILE="/opt/course/6/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

if grep -qE '^ARG +APP_VERSION' "$DOCKERFILE" && grep -qE '^ENV +APP_VERSION' "$DOCKERFILE"; then
    echo "Success: ARG APP_VERSION and ENV APP_VERSION are declared"
    exit 0
else
    echo "Error: Dockerfile needs both 'ARG APP_VERSION=v1.7' and 'ENV APP_VERSION=...'"
    exit 1
fi
