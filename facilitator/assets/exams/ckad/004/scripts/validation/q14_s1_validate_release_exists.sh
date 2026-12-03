#!/bin/bash

# Validate the release still exists

if helm list -n wrought 2>/dev/null | grep -q forge-web; then
    echo "Success: release forge-web exists"
    exit 0
else
    echo "Error: release forge-web not found in namespace wrought"
    exit 1
fi
