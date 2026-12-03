#!/bin/bash

# Validate that the release deployment runs 2 replicas

DEP=$(kubectl get deployments -n rudder -l app.kubernetes.io/instance=rudder-app -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$DEP" ]; then
    DEP="rudder-app"
fi

if ! kubectl get deployment "$DEP" -n rudder &> /dev/null; then
    echo "Error: no deployment for release 'rudder-app' found in namespace rudder"
    exit 1
fi

SPEC=$(kubectl get deployment "$DEP" -n rudder -o jsonpath='{.spec.replicas}' 2>/dev/null)
READY=$(kubectl get deployment "$DEP" -n rudder -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ "$SPEC" = "2" ] && [ -n "$READY" ] && [ "$READY" -ge 2 ] 2>/dev/null; then
    echo "Success: deployment $DEP runs 2 ready replicas"
    exit 0
else
    echo "Error: deployment $DEP has spec.replicas='$SPEC' readyReplicas='$READY' (expected 2 running)"
    exit 1
fi
