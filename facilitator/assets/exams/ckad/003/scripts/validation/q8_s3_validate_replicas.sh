#!/bin/bash

# Validate the replica count
REPLICAS=$(kubectl get deployment my-app -n grain -o jsonpath='{.spec.replicas}' 2>/dev/null)
if [ "$REPLICAS" = "4" ]; then
    echo "Success: replicas patched to 4"
    exit 0
else
    echo "Error: replicas is $REPLICAS (expected 4)"
    exit 1
fi
