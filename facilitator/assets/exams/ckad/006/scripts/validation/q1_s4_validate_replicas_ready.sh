#!/bin/bash

# Validate both app-deploy replicas are Ready

if ! kubectl get deployment app-deploy -n registry &> /dev/null; then
    echo "Error: Deployment 'app-deploy' does not exist in namespace registry"
    exit 1
fi

READY=$(kubectl get deployment app-deploy -n registry -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ "$READY" = "2" ]; then
    echo "Success: app-deploy has 2 ready replicas"
    exit 0
else
    echo "Error: app-deploy has '$READY' ready replicas (expected 2)"
    exit 1
fi
