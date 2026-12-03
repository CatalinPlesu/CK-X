#!/bin/bash

# Validate the Secret
if ! kubectl get secret crown-cred -n crown &> /dev/null; then
    echo "Error: Secret 'crown-cred' missing in namespace 'crown'"
    exit 1
fi
TOKEN=$(kubectl get secret crown-cred -n crown -o jsonpath='{.data.token}' 2>/dev/null | base64 -d 2>/dev/null)
if [ "$TOKEN" = "supersecret" ]; then
    echo "Success: Secret 'crown-cred' has token=supersecret"
    exit 0
else
    echo "Error: Secret 'crown-cred' value incorrect"
    exit 1
fi
