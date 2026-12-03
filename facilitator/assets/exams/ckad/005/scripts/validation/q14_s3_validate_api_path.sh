#!/bin/bash

# Validate /api -> api-svc:8080 - pair path, backend and port per path entry,
# iterating all rules/paths so ordering never matters
PAIRS=$(kubectl get ingress berth-ing -n berth -o jsonpath='{range .spec.rules[*].http.paths[*]}{.path}={.backend.service.name}:{.backend.service.port.number}{"\n"}{end}' 2>/dev/null)

if echo "$PAIRS" | grep -qEx "/api=api-svc:8080"; then
    echo "Success: /api routes to api-svc:8080"
    exit 0
else
    echo "Error: no path entry '/api' -> api-svc on port 8080 (got: $PAIRS)"
    exit 1
fi
