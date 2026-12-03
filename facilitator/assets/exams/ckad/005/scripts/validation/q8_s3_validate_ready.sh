#!/bin/bash

# Validate the latest capsize-agent pod is Ready

LATEST=$(kubectl get pods -n capsize -l app=capsize-agent --sort-by=.metadata.creationTimestamp -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null | tail -n 1)

if [ -z "$LATEST" ]; then
    echo "Error: no capsize-agent pods found in namespace 'capsize'"
    exit 1
fi

READY=$(kubectl get pod "$LATEST" -n capsize -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null)
if [ "$READY" = "true" ]; then
    echo "Success: latest pod $LATEST is Ready"
    exit 0
else
    echo "Error: latest pod $LATEST is not Ready"
    exit 1
fi
