#!/bin/bash

# Validate that localhost:5000/forge-server:v1 was pushed to the registry

TAGS=$(curl -sf http://localhost:5000/v2/forge-server/tags/list 2>/dev/null)

if [ -z "$TAGS" ]; then
    echo "Error: could not query the registry for forge-server (image not pushed?)"
    exit 1
fi

if echo "$TAGS" | grep -q '"v1"'; then
    echo "Success: forge-server:v1 is in the local registry"
    exit 0
else
    echo "Error: registry has no v1 tag for forge-server (got: $TAGS)"
    exit 1
fi
