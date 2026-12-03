#!/bin/bash

# Validate the pod exists

if kubectl get pod quench-agent -n quench &> /dev/null; then
    echo "Success: pod quench-agent exists"
    exit 0
else
    echo "Error: pod quench-agent does not exist in namespace quench"
    exit 1
fi
