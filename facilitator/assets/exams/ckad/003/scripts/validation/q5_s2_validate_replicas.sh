#!/bin/bash

# Validate the deployment replica count via the helm instance label
DEPLOY=$(kubectl get deployment -n wealth -l "app.kubernetes.io/instance=wealth-web" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$DEPLOY" ]; then
    echo "Error: no deployment found for release 'wealth-web'"
    exit 1
fi
REPLICAS=$(kubectl get deployment "$DEPLOY" -n wealth -o jsonpath='{.spec.replicas}' 2>/dev/null)
if [ "$REPLICAS" = "3" ]; then
    echo "Success: release deploys 3 replicas"
    exit 0
else
    echo "Error: release has $REPLICAS replicas (expected 3)"
    exit 1
fi
