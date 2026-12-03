#!/bin/bash

# Validate the helm release exists
if helm list -n bounty 2>/dev/null | grep -q "bounty-app"; then
    echo "Success: helm release 'bounty-app' exists in namespace 'bounty'"
    exit 0
else
    echo "Error: helm release 'bounty-app' not found in namespace 'bounty'"
    exit 1
fi
