#!/bin/bash

# Validate the pod exists and runs

if ! kubectl get pod billet-pod -n billet &> /dev/null; then
    echo "Error: pod billet-pod does not exist in namespace billet"
    exit 1
fi

PHASE=$(kubectl get pod billet-pod -n billet -o jsonpath='{.status.phase}' 2>/dev/null)

if [ "$PHASE" = "Running" ]; then
    echo "Success: pod billet-pod is Running"
    exit 0
else
    echo "Error: pod billet-pod phase is '$PHASE'"
    exit 1
fi
