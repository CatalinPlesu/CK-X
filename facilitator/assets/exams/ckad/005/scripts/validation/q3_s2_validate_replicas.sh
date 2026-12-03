#!/bin/bash

# Validate that keel-app was scaled to at least 3 replicas

if ! kubectl get deployment keel-app -n keel &> /dev/null; then
    echo "Error: Deployment 'keel-app' does not exist in namespace keel"
    exit 1
fi

REPLICAS=$(kubectl get deployment keel-app -n keel -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ -n "$REPLICAS" ] && [ "$REPLICAS" -ge 3 ] 2>/dev/null; then
    echo "Success: keel-app has $REPLICAS replicas (at least 3)"
    exit 0
else
    echo "Error: keel-app has '$REPLICAS' replicas (expected at least 3)"
    exit 1
fi
