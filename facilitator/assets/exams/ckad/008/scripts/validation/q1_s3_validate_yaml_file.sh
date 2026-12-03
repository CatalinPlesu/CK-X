#!/bin/bash

# Validate the dry-run YAML deliverable mentions the image and the env var.

F="/opt/course/1/out/core.yaml"
if [ ! -s "$F" ]; then
    echo "Error: $F does not exist or is empty"
    exit 1
fi

if ! grep -q "nginx:1.27-alpine" "$F"; then
    echo "Error: $F does not contain the image nginx:1.27-alpine"
    exit 1
fi

if ! grep -q "APP_ENV" "$F" || ! grep -q "prod" "$F"; then
    echo "Error: $F does not contain the APP_ENV=prod environment variable"
    exit 1
fi

echo "Success: $F contains the pod definition with image and env var"
exit 0
