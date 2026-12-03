#!/bin/bash

# Validate the namespace transformer placed the deployment correctly

if kubectl get deployment crucible-app -n crucible &> /dev/null; then
    echo "Success: Deployment crucible-app is in namespace crucible"
    exit 0
else
    echo "Error: Deployment crucible-app not found in namespace crucible"
    exit 1
fi
