#!/bin/bash

# Validate that the quay-app deployment has a ready pod

READY=$(kubectl get deployment quay-app -n quay -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ -n "$READY" ] && [ "$READY" -ge 1 ] 2>/dev/null; then
    echo "Success: $READY quay-app pod(s) ready"
    exit 0
else
    echo "Error: no ready quay-app pods (readyReplicas='$READY')"
    exit 1
fi
