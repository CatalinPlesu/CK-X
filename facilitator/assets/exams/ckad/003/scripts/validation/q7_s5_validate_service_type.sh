#!/bin/bash

# Validate the service type
SVC=$(kubectl get service -n abundance -l "app.kubernetes.io/instance=abundance-app" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$SVC" ]; then
    echo "Error: no service found for release 'abundance-app'"
    exit 1
fi
TYPE=$(kubectl get service "$SVC" -n abundance -o jsonpath='{.spec.type}' 2>/dev/null)
if [ "$TYPE" = "NodePort" ]; then
    echo "Success: service type is NodePort"
    exit 0
else
    echo "Error: service type is $TYPE (expected NodePort)"
    exit 1
fi
