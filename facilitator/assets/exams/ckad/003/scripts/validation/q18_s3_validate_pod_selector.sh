#!/bin/bash

# Validate the pod selector
SELECTOR=$(kubectl get networkpolicy allow-api -n merchant -o jsonpath='{.spec.podSelector.matchLabels.app}' 2>/dev/null)
if [ "$SELECTOR" = "api" ]; then
    echo "Success: allow-api targets app=api"
    exit 0
else
    echo "Error: pod selector incorrect (got '$SELECTOR')"
    exit 1
fi
