#!/bin/bash

# Validate a hashed forge-config configmap was generated

CM_NAME=$(kubectl get configmaps -n temper -o name 2>/dev/null | grep '^configmap/forge-config-' | head -1 | cut -d/ -f2)

if [ -n "$CM_NAME" ]; then
    echo "Success: generated ConfigMap $CM_NAME exists"
    exit 0
else
    echo "Error: no generated forge-config-<hash> ConfigMap found in temper"
    exit 1
fi
