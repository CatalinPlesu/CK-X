#!/bin/bash

# Validate the pods limit
PODS=$(kubectl get resourcequota throne-quota -n throne -o jsonpath='{.spec.hard.pods}' 2>/dev/null)
if [ "$PODS" = "4" ]; then
    echo "Success: pods limit is 4"
    exit 0
else
    echo "Error: pods limit is '$PODS' (expected 4)"
    exit 1
fi
