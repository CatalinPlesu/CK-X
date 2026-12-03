#!/bin/bash

# Validate that the release service is of type ClusterIP

SVC=$(kubectl get services -n rudder -l app.kubernetes.io/instance=rudder-app -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$SVC" ]; then
    SVC="rudder-app"
fi

if ! kubectl get service "$SVC" -n rudder &> /dev/null; then
    echo "Error: no service for release 'rudder-app' found in namespace rudder"
    exit 1
fi

TYPE=$(kubectl get service "$SVC" -n rudder -o jsonpath='{.spec.type}' 2>/dev/null)

if [ "$TYPE" = "ClusterIP" ]; then
    echo "Success: service $SVC is of type ClusterIP"
    exit 0
else
    echo "Error: service $SVC is of type '$TYPE' (expected ClusterIP)"
    exit 1
fi
