#!/bin/bash

# Validate the pod exists
if kubectl get pod crown-app -n crown &> /dev/null; then
    echo "Success: Pod 'crown-app' exists in namespace 'crown'"
    exit 0
else
    echo "Error: Pod 'crown-app' does not exist in namespace 'crown'"
    exit 1
fi
