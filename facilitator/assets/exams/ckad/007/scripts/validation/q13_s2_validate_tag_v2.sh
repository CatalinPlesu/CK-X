#!/bin/bash

# Validate tag v2 exists for repo q13/web in the local registry

TAGS=$(curl -s --max-time 10 localhost:5000/v2/q13/web/tags/list 2>/dev/null)
if printf '%s' "$TAGS" | grep -q '"v2"'; then
    echo "Success: registry lists tag v2 for q13/web"
    exit 0
else
    echo "Error: registry repo q13/web has no tag v2 (tags: $TAGS) - build and push localhost:5000/q13/web:v2"
    exit 1
fi
