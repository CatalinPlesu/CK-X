#!/bin/bash

# Validate the service type via the helm instance label
SVC=$(kubectl get service -n wealth -l "app.kubernetes.io/instance=wealth-web" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$SVC" ]; then
    echo "Error: no service found for release 'wealth-web'"
    exit 1
fi
TYPE=$(kubectl get service "$SVC" -n wealth -o jsonpath='{.spec.type}' 2>/dev/null)
if [ "$TYPE" = "ClusterIP" ]; then
    echo "Success: service type is ClusterIP"
    exit 0
else
    echo "Error: service type is $TYPE (expected ClusterIP)"
    exit 1
fi
