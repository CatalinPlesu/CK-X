#!/bin/bash

# Validate an allow policy: target app=api, from app=client, port 80

FOUND=""
for p in $(kubectl get networkpolicies -n anvil -o name 2>/dev/null); do
    TARGET=$(kubectl get "$p" -n anvil -o jsonpath='{.spec.podSelector.matchLabels.app}' 2>/dev/null)
    if [ "$TARGET" = "api" ]; then
        FROM=$(kubectl get "$p" -n anvil -o jsonpath='{.spec.ingress[0].from[0].podSelector.matchLabels.app}' 2>/dev/null)
        PORT=$(kubectl get "$p" -n anvil -o jsonpath='{.spec.ingress[0].ports[0].port}' 2>/dev/null)
        if [ "$FROM" = "client" ] && { [ "$PORT" = "80" ] || [ "$PORT" = "http" ]; }; then
            FOUND=1
            break
        fi
    fi
done

if [ -n "$FOUND" ]; then
    echo "Success: allow policy app=client -> app=api on port 80 exists"
    exit 0
else
    echo "Error: no policy allowing app=client to app=api on port 80"
    exit 1
fi
