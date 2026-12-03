#!/bin/bash

# Validate the container is ready
READY=$(kubectl get pod vault-pod -n vault -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null)
if [ "$READY" = "true" ]; then
    echo "Success: container is ready"
    exit 0
else
    echo "Error: container not ready"
    exit 1
fi
