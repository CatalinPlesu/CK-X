#!/bin/bash

# Validate that localhost:5000/quay-app:v1 was pushed to the registry

TAGS=$(curl -sf http://localhost:5000/v2/quay-app/tags/list 2>/dev/null)

if [ -z "$TAGS" ]; then
    echo "Error: could not query the registry for quay-app (image not pushed?)"
    exit 1
fi

if echo "$TAGS" | grep -q '"v1"'; then
    echo "Success: quay-app:v1 is in the local registry"
    exit 0
else
    echo "Error: registry has no v1 tag for quay-app (got: $TAGS)"
    exit 1
fi
