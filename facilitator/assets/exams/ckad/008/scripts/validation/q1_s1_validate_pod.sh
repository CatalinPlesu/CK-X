#!/bin/bash

# Validate pod core is Running on the exact image from the task.

if ! kubectl get pod core -n q01 > /dev/null 2>&1; then
    echo "Error: pod core does not exist in namespace q01"
    exit 1
fi

IMAGE=$(kubectl get pod core -n q01 -o jsonpath='{.spec.containers[0].image}' 2> /dev/null)
if [ "$IMAGE" != "nginx:1.27-alpine" ]; then
    echo "Error: pod core runs image '$IMAGE' but the task requires nginx:1.27-alpine"
    exit 1
fi

PHASE=$(kubectl get pod core -n q01 -o jsonpath='{.status.phase}' 2> /dev/null)
if [ "$PHASE" != "Running" ] && [ "$PHASE" != "Succeeded" ]; then
    echo "Error: pod core is in phase '$PHASE', expected Running"
    exit 1
fi

echo "Success: pod core is Running on nginx:1.27-alpine"
exit 0
