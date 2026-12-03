#!/bin/bash

# Validate pod api-client exists and is Running

if ! kubectl get pod api-client -n projtoken &> /dev/null; then
    echo "Error: pod 'api-client' does not exist in namespace projtoken"
    exit 1
fi

PHASE=$(kubectl get pod api-client -n projtoken -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod api-client is Running"
    exit 0
else
    echo "Error: pod api-client is in phase '$PHASE' (expected Running)"
    exit 1
fi
