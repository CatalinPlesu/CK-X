#!/bin/bash

# Validate the pod phase
PHASE=$(kubectl get pod vault-pod -n vault -o jsonpath='{.status.phase}' 2>/dev/null)
if [ "$PHASE" = "Running" ]; then
    echo "Success: pod is Running"
    exit 0
else
    echo "Error: pod phase is $PHASE (expected Running)"
    exit 1
fi
