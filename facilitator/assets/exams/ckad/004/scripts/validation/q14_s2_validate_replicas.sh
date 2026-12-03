#!/bin/bash

# Validate the rolled-back replica count

REPLICAS=$(kubectl get deployment forge-web -n wrought -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ "$REPLICAS" = "2" ]; then
    echo "Success: deployment is at 2 replicas"
    exit 0
else
    echo "Error: deployment has '$REPLICAS' replicas (expected 2)"
    exit 1
fi
