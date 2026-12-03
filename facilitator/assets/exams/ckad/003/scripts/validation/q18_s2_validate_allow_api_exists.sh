#!/bin/bash

# Validate the allow-api policy
if kubectl get networkpolicy allow-api -n merchant &> /dev/null; then
    echo "Success: NetworkPolicy 'allow-api' exists in namespace 'merchant'"
    exit 0
else
    echo "Error: NetworkPolicy 'allow-api' missing in namespace 'merchant'"
    exit 1
fi
