#!/bin/bash

# Validate the adapter container mounts a volume
MOUNT=$(kubectl get pod harvest-web -n harvest -o jsonpath='{.spec.containers[?(@.name=="adapter")].volumeMounts}' 2>/dev/null)
if [ -n "$MOUNT" ] && [ "$MOUNT" != " " ]; then
    echo "Success: adapter container mounts the shared volume"
    exit 0
else
    echo "Error: adapter container does not mount a volume"
    exit 1
fi
