#!/bin/bash

# Validate an ephemeral container was attached to the target pod

if ! kubectl get pod dinghy-app -n dinghy &> /dev/null; then
    echo "Error: pod dinghy-app does not exist in namespace dinghy"
    exit 1
fi

EPH=$(kubectl get pod dinghy-app -n dinghy -o jsonpath='{.spec.ephemeralContainers[*].name}' 2>/dev/null)

if [ -n "$EPH" ]; then
    echo "Success: ephemeral container attached to dinghy-app"
    exit 0
else
    echo "Error: no ephemeral container recorded on dinghy-app"
    exit 1
fi
