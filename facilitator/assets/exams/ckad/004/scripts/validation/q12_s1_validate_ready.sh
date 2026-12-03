#!/bin/bash

# Validate the deployment became ready

READY=$(kubectl get deployment tuyere-web -n tuyere -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ -n "$READY" ] && [ "$READY" = "2" ]; then
    echo "Success: 2 ready replicas"
    exit 0
else
    echo "Error: readyReplicas is '$READY' (expected 2)"
    exit 1
fi
