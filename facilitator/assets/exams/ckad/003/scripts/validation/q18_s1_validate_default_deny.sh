#!/bin/bash

# Validate the default-deny policy
if kubectl get networkpolicy default-deny -n merchant &> /dev/null; then
    echo "Success: default-deny NetworkPolicy exists in namespace 'merchant'"
    exit 0
else
    echo "Error: default-deny NetworkPolicy missing in namespace 'merchant'"
    exit 1
fi
