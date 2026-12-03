#!/bin/bash

# Validate that deployment quay-app exists in quay and uses the pushed image

if ! kubectl get deployment quay-app -n quay &> /dev/null; then
    echo "Error: Deployment 'quay-app' does not exist in namespace quay"
    exit 1
fi

IMG=$(kubectl get deployment quay-app -n quay -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

if [ "$IMG" = "localhost:5000/quay-app:v1" ]; then
    echo "Success: Deployment quay-app uses localhost:5000/quay-app:v1"
    exit 0
else
    echo "Error: Deployment quay-app uses image '$IMG' (expected localhost:5000/quay-app:v1)"
    exit 1
fi
