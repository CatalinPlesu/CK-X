#!/bin/bash

# Validate that the release deployment runs image tag 1.27-alpine

DEP=$(kubectl get deployments -n rudder -l app.kubernetes.io/instance=rudder-app -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$DEP" ]; then
    DEP="rudder-app"
fi

if ! kubectl get deployment "$DEP" -n rudder &> /dev/null; then
    echo "Error: no deployment for release 'rudder-app' found in namespace rudder"
    exit 1
fi

IMG=$(kubectl get deployment "$DEP" -n rudder -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

if [ "$IMG" = "nginx:1.27-alpine" ]; then
    echo "Success: deployment $DEP runs nginx:1.27-alpine"
    exit 0
else
    echo "Error: deployment $DEP runs image '$IMG' (expected nginx:1.27-alpine)"
    exit 1
fi
