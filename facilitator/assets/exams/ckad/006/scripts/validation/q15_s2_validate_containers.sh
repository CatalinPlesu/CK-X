#!/bin/bash

# Validate the pod has both containers named app and adapter

if ! kubectl get pod log-adapter -n logadapter &> /dev/null; then
    echo "Error: pod 'log-adapter' does not exist in namespace logadapter"
    exit 1
fi

NAMES=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.spec.containers[*].name}' 2>/dev/null)

if echo "$NAMES" | grep -qw 'app' && echo "$NAMES" | grep -qw 'adapter'; then
    echo "Success: containers 'app' and 'adapter' both exist"
    exit 0
else
    echo "Error: expected containers 'app' and 'adapter' (got: '$NAMES')"
    exit 1
fi
