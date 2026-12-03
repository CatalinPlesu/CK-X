#!/bin/bash

# Validate the /api path rule
PATHS=$(kubectl get ingress purse-ing -n purse -o jsonpath='{.spec.rules[*].http.paths}' 2>/dev/null)
if [[ "$PATHS" == *"/api"* && "$PATHS" == *"api-svc"* && "$PATHS" == *"8080"* ]]; then
    echo "Success: /api routes to api-svc:8080"
    exit 0
else
    echo "Error: /api rule incorrect"
    exit 1
fi
