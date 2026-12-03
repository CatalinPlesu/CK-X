#!/bin/bash

# Validate the deployment exists
if kubectl get deployment my-app -n grain &> /dev/null; then
    echo "Success: Deployment 'my-app' exists in namespace 'grain'"
    exit 0
else
    echo "Error: Deployment 'my-app' does not exist in namespace 'grain'"
    exit 1
fi
