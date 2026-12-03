#!/bin/bash

# Validate the pod exists and runs

if ! kubectl get pod compass-pod -n compass &> /dev/null; then
    echo "Error: pod compass-pod does not exist in namespace compass"
    exit 1
fi

PHASE=$(kubectl get pod compass-pod -n compass -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod compass-pod is Running"
    exit 0
else
    echo "Error: pod compass-pod phase is '$PHASE'"
    exit 1
fi
