#!/bin/bash

# Validate the liveness probe
LIVENESS=$(kubectl get pod mint-app -n mint -o jsonpath='{.spec.containers[0].livenessProbe.httpGet.port}' 2>/dev/null)
if [ "$LIVENESS" = "80" ]; then
    echo "Success: liveness probe uses httpGet on port 80"
    exit 0
else
    echo "Error: liveness probe incorrect (got '$LIVENESS')"
    exit 1
fi
