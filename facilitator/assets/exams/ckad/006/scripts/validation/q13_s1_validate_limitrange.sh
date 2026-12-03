#!/bin/bash

# Validate the LimitRange quota-limits exists in quota-ns

if kubectl get limitrange quota-limits -n quota-ns &> /dev/null; then
    echo "Success: LimitRange 'quota-limits' exists in namespace quota-ns"
    exit 0
else
    echo "Error: LimitRange 'quota-limits' does not exist in namespace quota-ns"
    exit 1
fi
