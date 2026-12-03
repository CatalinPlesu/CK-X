#!/bin/bash

# Validate that localhost:5000/forge-cli:v1 was pushed

TAGS=$(curl -sf http://localhost:5000/v2/forge-cli/tags/list 2>/dev/null)

if [ -n "$TAGS" ] && echo "$TAGS" | grep -q '"v1"'; then
    echo "Success: forge-cli:v1 is in the local registry"
    exit 0
else
    echo "Error: forge-cli:v1 not found in the registry (got: ${TAGS:-nothing})"
    exit 1
fi
