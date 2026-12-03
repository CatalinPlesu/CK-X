#!/bin/bash

# Validate the helm release exists
if helm list -n abundance 2>/dev/null | grep -q "abundance-app"; then
    echo "Success: helm release 'abundance-app' exists in namespace 'abundance'"
    exit 0
else
    echo "Error: helm release 'abundance-app' not found in namespace 'abundance'"
    exit 1
fi
