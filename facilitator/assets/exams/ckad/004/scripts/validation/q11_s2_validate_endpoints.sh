#!/bin/bash

# Validate the service actually matches pods now

if ! kubectl get service crucible-svc -n crucible &> /dev/null; then
    echo "Error: Service crucible-svc not found in namespace crucible"
    exit 1
fi

IPS=$(kubectl get endpoints crucible-svc -n crucible -o jsonpath='{.subsets[*].addresses[*].ip}' 2>/dev/null)

if [ -n "$IPS" ]; then
    echo "Success: crucible-svc has pod endpoints"
    exit 0
else
    echo "Error: crucible-svc has no endpoints (selector does not match the pod labels)"
    exit 1
fi
