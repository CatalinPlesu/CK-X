#!/bin/bash

# Validate the kustomize render updates the image to localhost:5000/myapp:v2

RENDER=$(kubectl kustomize /opt/course/4 2>/dev/null) || true

if [ -z "$RENDER" ]; then
    echo "Error: kubectl kustomize /opt/course/4 rendered nothing (broken kustomization?)"
    exit 1
fi

if printf '%s\n' "$RENDER" | grep -q 'name: myapp' && printf '%s\n' "$RENDER" | grep -q 'localhost:5000/myapp:v2'; then
    echo "Success: render produces Deployment myapp with image localhost:5000/myapp:v2"
    exit 0
else
    echo "Error: rendered output does not show Deployment myapp with image localhost:5000/myapp:v2"
    exit 1
fi
