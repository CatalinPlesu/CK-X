#!/bin/bash

# Validate the release still exists

if helm list -n galleon 2>/dev/null | grep -q galleon-app; then
    echo "Success: release galleon-app exists in namespace galleon"
    exit 0
else
    echo "Error: release galleon-app not found in namespace galleon"
    exit 1
fi
