#!/bin/bash

# Validate kubectl kustomize renders the directory cleanly

RENDER=$(kubectl kustomize /opt/course/3 2>/dev/null)

if [ $? -ne 0 ]; then
    echo "Error: kubectl kustomize /opt/course/3 failed (invalid kustomization?)"
    exit 1
fi

if [ -z "$RENDER" ]; then
    echo "Error: kubectl kustomize /opt/course/3 rendered nothing"
    exit 1
fi

if printf '%s\n' "$RENDER" | grep -q 'app-config' && printf '%s\n' "$RENDER" | grep -q 'db-secret'; then
    echo "Success: kustomize renders both generated resources"
    exit 0
else
    echo "Error: rendered output is missing app-config or db-secret"
    exit 1
fi
