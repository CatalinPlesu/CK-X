#!/bin/bash

# Validate capabilities are dropped

DROPS=$(kubectl get pod guard-pod -n ingot -o jsonpath='{.spec.containers[0].securityContext.capabilities.drop}' 2>/dev/null)

if echo "$DROPS" | grep -q 'ALL'; then
    echo "Success: capabilities drop ALL is set"
    exit 0
else
    echo "Error: capabilities.drop is '$DROPS' (expected [ALL])"
    exit 1
fi
