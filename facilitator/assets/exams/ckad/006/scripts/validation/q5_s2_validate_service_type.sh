#!/bin/bash

# Validate the Service belonging to web-nginx is of type NodePort

FOUND=""
for svc in $(kubectl get services -n helm-ns -o name 2>/dev/null); do
    printf '%s\n' "$svc" | grep -q 'web-nginx' || continue
    TYPE=$(kubectl get "$svc" -n helm-ns -o jsonpath='{.spec.type}' 2>/dev/null)
    if [ "$TYPE" = "NodePort" ]; then
        FOUND=1
        break
    fi
done

if [ -n "$FOUND" ]; then
    echo "Success: the web-nginx Service is of type NodePort"
    exit 0
else
    echo "Error: no Service containing 'web-nginx' has type NodePort"
    exit 1
fi
