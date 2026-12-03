#!/bin/bash

# Validate the Deployment myapp exists in the kustover namespace

if kubectl get deployment myapp -n kustover &> /dev/null; then
    echo "Success: Deployment myapp exists in namespace kustover"
    exit 0
else
    echo "Error: Deployment 'myapp' not found in namespace kustover (was kubectl apply -k run?)"
    exit 1
fi
