#!/bin/bash

# Validate the readiness probe
READINESS=$(kubectl get pod mint-app -n mint -o jsonpath='{.spec.containers[0].readinessProbe}' 2>/dev/null)
if [ -n "$READINESS" ] && [ "$READINESS" != " " ]; then
    echo "Success: readiness probe is present"
    exit 0
else
    echo "Error: readiness probe missing"
    exit 1
fi
