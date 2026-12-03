#!/bin/bash

# Validate the latest capsize-agent pod is in the Running phase

LATEST=$(kubectl get pods -n capsize -l app=capsize-agent --sort-by=.metadata.creationTimestamp -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null | tail -n 1)

if [ -z "$LATEST" ]; then
    echo "Error: no capsize-agent pods found in namespace 'capsize'"
    exit 1
fi

PHASE=$(kubectl get pod "$LATEST" -n capsize -o jsonpath='{.status.phase}' 2>/dev/null)
if [ "$PHASE" = "Running" ]; then
    echo "Success: latest pod $LATEST is Running"
    exit 0
else
    echo "Error: latest pod $LATEST phase is $PHASE (expected Running)"
    exit 1
fi
