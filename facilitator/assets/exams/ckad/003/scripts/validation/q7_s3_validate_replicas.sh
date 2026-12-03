#!/bin/bash

# Validate the replica count
DEPLOY=$(kubectl get deployment -n abundance -l "app.kubernetes.io/instance=abundance-app" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$DEPLOY" ]; then
    echo "Error: no deployment found for release 'abundance-app'"
    exit 1
fi
REPLICAS=$(kubectl get deployment "$DEPLOY" -n abundance -o jsonpath='{.spec.replicas}' 2>/dev/null)
if [ "$REPLICAS" = "2" ]; then
    echo "Success: release runs 2 replicas"
    exit 0
else
    echo "Error: release runs $REPLICAS replicas (expected 2)"
    exit 1
fi
