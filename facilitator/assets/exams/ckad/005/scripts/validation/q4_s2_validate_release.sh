#!/bin/bash

# Validate that helm release rudder-app exists in rudder with status deployed

LINE=$(helm list -n rudder 2>/dev/null | grep '^rudder-app')

if [ -z "$LINE" ]; then
    echo "Error: helm release 'rudder-app' not found in namespace rudder"
    exit 1
fi

if echo "$LINE" | grep -qw deployed; then
    echo "Success: release rudder-app is deployed in namespace rudder"
    exit 0
else
    echo "Error: release rudder-app found but status is not deployed (line: $LINE)"
    exit 1
fi
