#!/bin/bash

# Validate the ingress rule
FROM=$(kubectl get networkpolicy allow-api -n merchant -o jsonpath='{.spec.ingress[0].from[0].podSelector.matchLabels.app}' 2>/dev/null)
PORT=$(kubectl get networkpolicy allow-api -n merchant -o jsonpath='{.spec.ingress[0].ports[0].port}' 2>/dev/null)
if [ "$FROM" = "web" ] && [ "$PORT" = "80" ]; then
    echo "Success: allows ingress from app=web on port 80"
    exit 0
else
    echo "Error: ingress rule incorrect (from: $FROM / port: $PORT)"
    exit 1
fi
