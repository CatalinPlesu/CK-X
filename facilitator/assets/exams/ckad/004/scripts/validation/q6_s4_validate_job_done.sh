#!/bin/bash

# Validate the verification Job ran to completion

if ! kubectl get job version-check -n kiln &> /dev/null; then
    echo "Error: Job 'version-check' does not exist in namespace kiln"
    exit 1
fi

SUCCEEDED=$(kubectl get job version-check -n kiln -o jsonpath='{.status.succeeded}' 2>/dev/null)

if [ -n "$SUCCEEDED" ] && [ "$SUCCEEDED" -ge 1 ] 2>/dev/null; then
    echo "Success: Job version-check completed"
    exit 0
else
    echo "Error: Job version-check has not completed (succeeded='$SUCCEEDED')"
    exit 1
fi
