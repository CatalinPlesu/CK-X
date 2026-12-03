#!/bin/bash

# Validate the version baked into the image actually prints

LOGS=$(kubectl logs job/version-check -n kiln 2>/dev/null)

if echo "$LOGS" | grep -q 'APP_VERSION=v1.7'; then
    echo "Success: Job logs show APP_VERSION=v1.7"
    exit 0
else
    echo "Error: Job logs are '$LOGS' (expected APP_VERSION=v1.7)"
    exit 1
fi
