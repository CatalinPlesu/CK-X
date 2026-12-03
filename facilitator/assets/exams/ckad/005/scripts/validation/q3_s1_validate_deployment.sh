#!/bin/bash

# Validate that deployment keel-app exists in keel

if kubectl get deployment keel-app -n keel &> /dev/null; then
    echo "Success: Deployment keel-app exists in namespace keel"
    exit 0
else
    echo "Error: Deployment keel-app not found in namespace keel"
    exit 1
fi
