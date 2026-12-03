#!/bin/bash

# Validate the conforming pod policy-check is Running (LimitRange defaults applied cleanly)

if ! kubectl get pod policy-check -n quota-ns &> /dev/null; then
    echo "Error: pod 'policy-check' does not exist in namespace quota-ns"
    exit 1
fi

PHASE=$(kubectl get pod policy-check -n quota-ns -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod policy-check is Running under the namespace policies"
    exit 0
else
    echo "Error: pod policy-check is in phase '$PHASE' (expected Running)"
    exit 1
fi
