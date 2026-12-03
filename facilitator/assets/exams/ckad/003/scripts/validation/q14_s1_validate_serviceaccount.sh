#!/bin/bash

# Validate the ServiceAccount
if kubectl get serviceaccount silk-reader -n silk &> /dev/null; then
    echo "Success: ServiceAccount 'silk-reader' exists in namespace 'silk'"
    exit 0
else
    echo "Error: ServiceAccount 'silk-reader' missing in namespace 'silk'"
    exit 1
fi
