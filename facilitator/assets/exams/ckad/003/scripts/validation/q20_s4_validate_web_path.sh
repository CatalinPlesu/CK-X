#!/bin/bash

# Validate the /web path rule
PATHS=$(kubectl get ingress purse-ing -n purse -o jsonpath='{.spec.rules[*].http.paths}' 2>/dev/null)
if [[ "$PATHS" == *"/web"* && "$PATHS" == *"web-svc"* ]]; then
    echo "Success: /web routes to web-svc"
    exit 0
else
    echo "Error: /web rule incorrect"
    exit 1
fi
