#!/bin/bash

# Validate the broken-app Deployment has 2 ready replicas after the rescue

if ! kubectl get deployment broken-app -n helm-rescue &> /dev/null; then
    echo "Error: Deployment 'broken-app' does not exist in namespace helm-rescue"
    exit 1
fi

READY=$(kubectl get deployment broken-app -n helm-rescue -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ "$READY" = "2" ]; then
    echo "Success: broken-app has 2 ready replicas"
    exit 0
else
    echo "Error: broken-app has '$READY' ready replicas (expected 2)"
    exit 1
fi
