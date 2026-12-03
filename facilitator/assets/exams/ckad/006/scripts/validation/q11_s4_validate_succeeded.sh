#!/bin/bash

# Validate the Job reached succeeded == 1

if ! kubectl get job data-processor -n initjob &> /dev/null; then
    echo "Error: Job 'data-processor' does not exist in namespace initjob"
    exit 1
fi

SUCCEEDED=$(kubectl get job data-processor -n initjob -o jsonpath='{.status.succeeded}' 2>/dev/null)

if [ "$SUCCEEDED" = "1" ]; then
    echo "Success: Job data-processor completed successfully (succeeded=1)"
    exit 0
else
    echo "Error: Job data-processor status.succeeded is '$SUCCEEDED' (expected 1)"
    exit 1
fi
