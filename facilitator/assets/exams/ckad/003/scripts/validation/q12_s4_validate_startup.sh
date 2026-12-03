#!/bin/bash

# Validate the startup probe
STARTUP=$(kubectl get pod mint-app -n mint -o jsonpath='{.spec.containers[0].startupProbe}' 2>/dev/null)
if [ -n "$STARTUP" ] && [ "$STARTUP" != " " ]; then
    echo "Success: startup probe is present"
    exit 0
else
    echo "Error: startup probe missing"
    exit 1
fi
