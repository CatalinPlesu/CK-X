#!/bin/bash

# Validate the StatefulSet db-ss exists with 2 ready replicas

if ! kubectl get statefulset db-ss -n headless &> /dev/null; then
    echo "Error: StatefulSet 'db-ss' does not exist in namespace headless"
    exit 1
fi

READY=$(kubectl get statefulset db-ss -n headless -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ "$READY" = "2" ]; then
    echo "Success: StatefulSet db-ss exists with 2 ready replicas"
    exit 0
else
    echo "Error: StatefulSet db-ss has '$READY' ready replicas (expected 2)"
    exit 1
fi
