#!/bin/bash

# Validate the LimitRange
if kubectl get limitrange throne-limits -n throne &> /dev/null; then
    echo "Success: LimitRange 'throne-limits' exists in namespace 'throne'"
    exit 0
else
    echo "Error: LimitRange 'throne-limits' missing in namespace 'throne'"
    exit 1
fi
