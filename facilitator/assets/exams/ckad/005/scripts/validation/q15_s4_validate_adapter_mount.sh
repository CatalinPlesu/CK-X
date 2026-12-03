#!/bin/bash

# Validate the adapter container mounts log-vol
MOUNTS=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.spec.containers[?(@.name=="adapter")].volumeMounts[*].name}' 2>/dev/null)
if [[ "$MOUNTS" == *"log-vol"* ]]; then
    echo "Success: adapter container mounts the shared volume 'log-vol'"
    exit 0
else
    echo "Error: adapter container does not mount 'log-vol' (got mounts: $MOUNTS)"
    exit 1
fi
