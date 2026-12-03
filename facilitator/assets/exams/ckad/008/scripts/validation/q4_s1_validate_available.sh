#!/bin/bash

# Validate the deployment is available after the rollback arc.

if ! kubectl -n q04 wait --for=condition=available deployment/roll --timeout=120s > /dev/null 2>&1; then
    kubectl -n q04 get deployment roll 2> /dev/null
    echo "Error: deployment roll is not available"
    exit 1
fi

echo "Success: deployment roll is available"
exit 0
