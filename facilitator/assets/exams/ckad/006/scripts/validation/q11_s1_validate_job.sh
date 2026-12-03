#!/bin/bash

# Validate the Job data-processor exists in initjob

if kubectl get job data-processor -n initjob &> /dev/null; then
    echo "Success: Job 'data-processor' exists in namespace initjob"
    exit 0
else
    echo "Error: Job 'data-processor' does not exist in namespace initjob"
    exit 1
fi
