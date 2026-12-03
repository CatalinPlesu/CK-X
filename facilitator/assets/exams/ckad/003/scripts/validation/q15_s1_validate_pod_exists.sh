#!/bin/bash

# Validate the pod exists
if kubectl get pod jewel-pod -n jewel &> /dev/null; then
    echo "Success: Pod 'jewel-pod' exists in namespace 'jewel'"
    exit 0
else
    echo "Error: Pod 'jewel-pod' does not exist in namespace 'jewel'"
    exit 1
fi
