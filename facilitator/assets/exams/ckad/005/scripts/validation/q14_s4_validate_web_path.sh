#!/bin/bash

# Validate /web -> web-svc:80 - pair path, backend and port per path entry,
# iterating all rules/paths so ordering never matters
PAIRS=$(kubectl get ingress berth-ing -n berth -o jsonpath='{range .spec.rules[*].http.paths[*]}{.path}={.backend.service.name}:{.backend.service.port.number}{"\n"}{end}' 2>/dev/null)

if echo "$PAIRS" | grep -qEx "/web=web-svc:80"; then
    echo "Success: /web routes to web-svc:80"
    exit 0
else
    echo "Error: no path entry '/web' -> web-svc on port 80 (got: $PAIRS)"
    exit 1
fi
