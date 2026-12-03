#!/bin/bash

# Validate the default CPU
CPU=$(kubectl get limitrange throne-limits -n throne -o jsonpath='{.spec.limits[0].default.cpu}' 2>/dev/null)
if [ "$CPU" = "500m" ]; then
    echo "Success: default CPU limit is 500m"
    exit 0
else
    echo "Error: default CPU is '$CPU' (expected 500m)"
    exit 1
fi
