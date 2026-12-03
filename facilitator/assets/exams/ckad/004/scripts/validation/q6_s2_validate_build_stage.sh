#!/bin/bash

# Validate no build command leaked into the final stage

DOCKERFILE="/opt/course/6/Dockerfile"

if [ ! -f "$DOCKERFILE" ]; then
    echo "Error: Dockerfile not found at $DOCKERFILE"
    exit 1
fi

LAST_FROM_LINE=$(grep -nE '^[[:space:]]*FROM ' "$DOCKERFILE" | tail -1 | cut -d: -f1)

if [ -z "$LAST_FROM_LINE" ]; then
    echo "Error: no FROM stage found in the Dockerfile"
    exit 1
fi

if sed -n "${LAST_FROM_LINE},\$p" "$DOCKERFILE" | grep -qE 'RUN +(go build|go mod|go install)'; then
    echo "Error: a 'go build' RUN appears after the final FROM; builds belong in the builder stage"
    exit 1
fi

echo "Success: build tooling stays in the builder stage"
exit 0
