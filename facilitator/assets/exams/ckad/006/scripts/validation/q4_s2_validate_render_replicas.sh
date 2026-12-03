#!/bin/bash

# Validate the kustomize render scales the Deployment to 3 replicas

RENDER=$(kubectl kustomize /opt/course/4 2>/dev/null) || true

if [ -z "$RENDER" ]; then
    echo "Error: kubectl kustomize /opt/course/4 rendered nothing (broken kustomization?)"
    exit 1
fi

if printf '%s\n' "$RENDER" | grep -qE '^[[:space:]]*replicas: 3[[:space:]]*$'; then
    echo "Success: render shows 3 replicas"
    exit 0
else
    echo "Error: rendered output does not show replicas: 3"
    exit 1
fi
