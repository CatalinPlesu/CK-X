#!/bin/bash

# Validate the pod reports Ready

READY=$(kubectl get pod quench-agent -n quench -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)

if [ "$READY" = "True" ]; then
    echo "Success: pod is Ready"
    exit 0
else
    echo "Error: pod Ready condition is '$READY'"
    exit 1
fi
