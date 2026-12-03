#!/bin/bash

# Validate the pod exists and runs

if ! kubectl get pod guard-pod -n ingot &> /dev/null; then
    echo "Error: pod guard-pod does not exist in namespace ingot"
    exit 1
fi

PHASE=$(kubectl get pod guard-pod -n ingot -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod guard-pod is Running"
    exit 0
else
    echo "Error: pod guard-pod phase is '$PHASE'"
    exit 1
fi
