#!/bin/bash

# Validate that localhost:5000/forge-report:v1.7 was pushed

TAGS=$(curl -sf http://localhost:5000/v2/forge-report/tags/list 2>/dev/null)

if [ -n "$TAGS" ] && echo "$TAGS" | grep -q '"v1.7"'; then
    echo "Success: forge-report:v1.7 is in the local registry"
    exit 0
else
    echo "Error: forge-report:v1.7 not found in the registry (got: ${TAGS:-nothing})"
    exit 1
fi
