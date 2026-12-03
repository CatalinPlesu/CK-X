#!/bin/bash

# Validate the pod exists
if kubectl get pod mint-app -n mint &> /dev/null; then
    echo "Success: Pod 'mint-app' exists in namespace 'mint'"
    exit 0
else
    echo "Error: Pod 'mint-app' does not exist in namespace 'mint'"
    exit 1
fi
