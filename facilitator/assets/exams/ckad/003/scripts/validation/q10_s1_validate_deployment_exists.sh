#!/bin/bash

# Validate the deployment exists
if kubectl get deployment prosperity-app -n prosperity &> /dev/null; then
    echo "Success: Deployment 'prosperity-app' exists in namespace 'prosperity'"
    exit 0
else
    echo "Error: Deployment 'prosperity-app' does not exist in namespace 'prosperity'"
    exit 1
fi
