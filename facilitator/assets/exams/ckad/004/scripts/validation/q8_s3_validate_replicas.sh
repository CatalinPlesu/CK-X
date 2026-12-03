#!/bin/bash

# Validate the replica patch

REPLICAS=$(kubectl get deployment ember-app -n ember -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ "$REPLICAS" = "4" ]; then
    echo "Success: deployment has 4 replicas"
    exit 0
else
    echo "Error: deployment has '$REPLICAS' replicas (expected 4)"
    exit 1
fi
