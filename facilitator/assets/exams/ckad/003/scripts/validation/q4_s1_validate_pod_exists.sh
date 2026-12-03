#!/bin/bash

# Validate the pod exists
if kubectl get pod harvest-web -n harvest &> /dev/null; then
    echo "Success: Pod 'harvest-web' exists in namespace 'harvest'"
    exit 0
else
    echo "Error: Pod 'harvest-web' does not exist in namespace 'harvest'"
    exit 1
fi
