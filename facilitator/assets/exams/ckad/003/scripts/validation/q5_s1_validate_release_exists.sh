#!/bin/bash

# Validate the helm release exists
if helm list -n wealth 2>/dev/null | grep -q "wealth-web"; then
    echo "Success: helm release 'wealth-web' exists in namespace 'wealth'"
    exit 0
else
    echo "Error: helm release 'wealth-web' not found in namespace 'wealth'"
    exit 1
fi
