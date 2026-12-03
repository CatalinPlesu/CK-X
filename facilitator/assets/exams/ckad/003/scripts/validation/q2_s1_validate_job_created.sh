#!/bin/bash

# Validate the Job 'gold-miner' exists
if kubectl get job gold-miner -n gold &> /dev/null; then
    echo "Success: Job 'gold-miner' exists in namespace 'gold'"
    exit 0
else
    echo "Error: Job 'gold-miner' does not exist in namespace 'gold'"
    exit 1
fi
