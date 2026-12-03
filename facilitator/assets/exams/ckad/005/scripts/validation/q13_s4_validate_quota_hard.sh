#!/bin/bash

# Validate the quota hard limits (spec-only, no pods required)
PODS=$(kubectl get resourcequota dockyard-quota -n dockyard -o jsonpath='{.spec.hard.pods}' 2>/dev/null)
CPUREQ=$(kubectl get resourcequota dockyard-quota -n dockyard -o jsonpath='{.spec.hard.requests\.cpu}' 2>/dev/null)

if [ "$PODS" = "4" ] && { [ "$CPUREQ" = "1" ] || [ "$CPUREQ" = "1000m" ]; }; then
    echo "Success: quota hard limits are pods=4 and requests.cpu=1"
    exit 0
else
    echo "Error: hard limits wrong - pods '$PODS' (want 4), requests.cpu '$CPUREQ' (want 1)"
    exit 1
fi
