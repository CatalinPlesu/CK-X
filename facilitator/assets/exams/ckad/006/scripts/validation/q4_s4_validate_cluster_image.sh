#!/bin/bash

# Validate the cluster Deployment myapp uses image localhost:5000/myapp:v2

if ! kubectl get deployment myapp -n kustover &> /dev/null; then
    echo "Error: Deployment 'myapp' does not exist in namespace kustover"
    exit 1
fi

IMAGE=$(kubectl get deployment myapp -n kustover -o jsonpath='{.spec.template.spec.containers[*].image}' 2>/dev/null)

if [ "$IMAGE" = "localhost:5000/myapp:v2" ]; then
    echo "Success: cluster Deployment myapp uses localhost:5000/myapp:v2"
    exit 0
else
    echo "Error: cluster image is '$IMAGE' (expected localhost:5000/myapp:v2)"
    exit 1
fi
