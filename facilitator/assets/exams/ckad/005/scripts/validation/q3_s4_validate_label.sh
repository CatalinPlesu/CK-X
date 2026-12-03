#!/bin/bash

# Validate that the keel-app pod template carries the tier=web label

if ! kubectl get deployment keel-app -n keel &> /dev/null; then
    echo "Error: Deployment 'keel-app' does not exist in namespace keel"
    exit 1
fi

TIER=$(kubectl get deployment keel-app -n keel -o jsonpath='{.spec.template.metadata.labels.tier}' 2>/dev/null)

if [ "$TIER" = "web" ]; then
    echo "Success: keel-app pod template carries tier=web"
    exit 0
else
    echo "Error: keel-app pod template has tier='$TIER' (expected web)"
    exit 1
fi
