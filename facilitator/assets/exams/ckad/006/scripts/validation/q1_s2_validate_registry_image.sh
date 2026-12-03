#!/bin/bash

# Validate that localhost:5000/myapp:v1 was pushed to the registry

TAGS=$(curl -sf http://localhost:5000/v2/myapp/tags/list 2>/dev/null)

if [ -z "$TAGS" ]; then
    echo "Error: could not query the registry for myapp (image not pushed?)"
    exit 1
fi

if echo "$TAGS" | grep -q '"v1"'; then
    echo "Success: myapp:v1 is in the local registry"
    exit 0
else
    echo "Error: registry has no v1 tag for myapp (got: $TAGS)"
    exit 1
fi
