#!/bin/bash

# Validate the LimitRange
if kubectl get limitrange dockyard-limits -n dockyard &> /dev/null; then
    echo "Success: LimitRange 'dockyard-limits' exists in namespace 'dockyard'"
    exit 0
else
    echo "Error: LimitRange 'dockyard-limits' missing in namespace 'dockyard'"
    exit 1
fi
