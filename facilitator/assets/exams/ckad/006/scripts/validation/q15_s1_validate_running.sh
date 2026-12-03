#!/bin/bash

# Validate pod log-adapter exists and is Running

if ! kubectl get pod log-adapter -n logadapter &> /dev/null; then
    echo "Error: pod 'log-adapter' does not exist in namespace logadapter"
    exit 1
fi

PHASE=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod log-adapter is Running"
    exit 0
else
    echo "Error: pod log-adapter is in phase '$PHASE' (expected Running)"
    exit 1
fi
