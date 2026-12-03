#!/bin/bash

# Validate the pod exists
if kubectl get pod vault-pod -n vault &> /dev/null; then
    echo "Success: Pod 'vault-pod' exists in namespace 'vault'"
    exit 0
else
    echo "Error: Pod 'vault-pod' does not exist in namespace 'vault'"
    exit 1
fi
