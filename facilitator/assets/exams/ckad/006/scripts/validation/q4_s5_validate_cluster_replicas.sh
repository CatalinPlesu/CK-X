#!/bin/bash

# Validate the cluster Deployment myapp is scaled to 3 replicas

if ! kubectl get deployment myapp -n kustover &> /dev/null; then
    echo "Error: Deployment 'myapp' does not exist in namespace kustover"
    exit 1
fi

REPLICAS=$(kubectl get deployment myapp -n kustover -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ "$REPLICAS" = "3" ]; then
    echo "Success: cluster Deployment myapp has 3 replicas"
    exit 0
else
    echo "Error: cluster replicas is '$REPLICAS' (expected 3)"
    exit 1
fi
