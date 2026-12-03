#!/bin/bash

# Validate the pod exists and runs

if ! kubectl get pod galley-pod -n galley &> /dev/null; then
    echo "Error: pod galley-pod does not exist in namespace galley"
    exit 1
fi

PHASE=$(kubectl get pod galley-pod -n galley -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod galley-pod is Running"
    exit 0
else
    echo "Error: pod galley-pod phase is '$PHASE'"
    exit 1
fi
