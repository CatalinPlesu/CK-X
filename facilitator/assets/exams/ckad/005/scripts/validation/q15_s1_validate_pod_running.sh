#!/bin/bash

# Validate the pod exists and is Running
PHASE=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.status.phase}' 2>/dev/null)
if [ "$PHASE" = "Running" ]; then
    echo "Success: Pod 'skiff-processor' exists in namespace 'skiff' and is Running"
    exit 0
else
    echo "Error: Pod 'skiff-processor' not Running in namespace 'skiff' (phase: '$PHASE')"
    exit 1
fi
