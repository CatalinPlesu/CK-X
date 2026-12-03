#!/bin/bash

# Validate 2 replicas are Running/Ready

SPEC=$(kubectl get deployment galleon-app -n galleon -o jsonpath='{.spec.replicas}' 2>/dev/null)
READY=$(kubectl get deployment galleon-app -n galleon -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
READY=${READY:-0}

if [ "$SPEC" = "2" ] && [ "$READY" = "2" ]; then
    echo "Success: deployment galleon-app has 2 ready replicas"
    exit 0
else
    echo "Error: spec.replicas=$SPEC readyReplicas=$READY (expected 2/2)"
    exit 1
fi
