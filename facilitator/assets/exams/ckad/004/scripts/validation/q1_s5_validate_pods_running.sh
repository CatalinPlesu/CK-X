#!/bin/bash

# Validate that the forge-app deployment has ready pods

READY=$(kubectl get deployment forge-app -n forge -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ -n "$READY" ] && [ "$READY" -ge 1 ] 2>/dev/null; then
    echo "Success: $READY forge-app pod(s) ready"
    exit 0
else
    echo "Error: no ready forge-app pods (readyReplicas='$READY')"
    exit 1
fi
