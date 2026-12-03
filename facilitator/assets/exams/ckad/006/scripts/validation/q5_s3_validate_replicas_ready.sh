#!/bin/bash

# Validate the web-nginx Deployment has 2 ready replicas

FOUND=0
for dep in $(kubectl get deployments -n helm-ns -o name 2>/dev/null); do
    printf '%s\n' "$dep" | grep -q 'web-nginx' || continue
    FOUND=1
    READY=$(kubectl get "$dep" -n helm-ns -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    break
done

if [ "$FOUND" -eq 0 ]; then
    echo "Error: no Deployment containing 'web-nginx' found in namespace helm-ns"
    exit 1
fi

if [ "$READY" = "2" ]; then
    echo "Success: web-nginx has 2 ready replicas"
    exit 0
else
    echo "Error: web-nginx has '$READY' ready replicas (expected 2)"
    exit 1
fi
