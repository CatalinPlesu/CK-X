#!/bin/bash

# Validate the projected serviceaccount token
VOLUMES=$(kubectl get pod crown-app -n crown -o jsonpath='{.spec.volumes}' 2>/dev/null)
if [[ "$VOLUMES" == *"serviceAccountToken"* && "$VOLUMES" == *"crown-aud"* ]]; then
    echo "Success: projected SA token with audience crown-aud"
    exit 0
else
    echo "Error: projected SA token missing or audience incorrect"
    exit 1
fi
