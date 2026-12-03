#!/bin/bash

# Validate tag v1 exists for repo q13/web in the local registry

TAGS=$(curl -s --max-time 10 localhost:5000/v2/q13/web/tags/list 2>/dev/null)
if printf '%s' "$TAGS" | grep -q '"v1"'; then
    echo "Success: registry lists tag v1 for q13/web"
    exit 0
else
    echo "Error: registry repo q13/web has no tag v1 (tags: $TAGS) - build and push localhost:5000/q13/web:v1"
    exit 1
fi
