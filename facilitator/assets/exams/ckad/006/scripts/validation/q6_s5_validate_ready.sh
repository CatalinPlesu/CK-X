#!/bin/bash

# Validate the web-nginx Deployment has 2 ready replicas after the rollback

if ! kubectl get deployment web-nginx -n helm-roll &> /dev/null; then
    echo "Error: Deployment 'web-nginx' does not exist in namespace helm-roll"
    exit 1
fi

READY=$(kubectl get deployment web-nginx -n helm-roll -o jsonpath='{.status.readyReplicas}' 2>/dev/null)

if [ "$READY" = "2" ]; then
    echo "Success: web-nginx has 2 ready replicas"
    exit 0
else
    echo "Error: web-nginx has '$READY' ready replicas (expected 2)"
    exit 1
fi
