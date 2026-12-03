#!/bin/bash

# Validate that keel-app runs nginx:1.27

if ! kubectl get deployment keel-app -n keel &> /dev/null; then
    echo "Error: Deployment 'keel-app' does not exist in namespace keel"
    exit 1
fi

IMG=$(kubectl get deployment keel-app -n keel -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

if [ "$IMG" = "nginx:1.27" ]; then
    echo "Success: keel-app runs nginx:1.27"
    exit 0
else
    echo "Error: keel-app runs image '$IMG' (expected nginx:1.27)"
    exit 1
fi
