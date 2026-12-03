#!/bin/bash

# Validate both container names
CONTAINERS=$(kubectl get pod skiff-processor -n skiff -o jsonpath='{.spec.containers[*].name}' 2>/dev/null)
if [[ "$CONTAINERS" == *"main"* && "$CONTAINERS" == *"adapter"* ]]; then
    echo "Success: containers 'main' and 'adapter' are present"
    exit 0
else
    echo "Error: containers missing (got '$CONTAINERS')"
    exit 1
fi
