#!/bin/bash

# Validate the generated ConfigMap
CM=$(kubectl get configmap -n coin -o name 2>/dev/null | grep 'configmap/app-config-prod' | head -1 | sed 's|configmap/||')
if [ -n "$CM" ]; then
    echo "Success: generated ConfigMap $CM exists"
    exit 0
else
    echo "Error: no generated ConfigMap (app-config-prod-*) found in namespace 'coin'"
    exit 1
fi
