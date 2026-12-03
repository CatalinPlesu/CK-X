#!/bin/bash

# Validate the pod is Running

PHASE=$(kubectl get pod quench-agent -n quench -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod is Running"
    exit 0
else
    echo "Error: pod phase is '$PHASE' (expected Running)"
    exit 1
fi
