#!/bin/bash

# Validate the probe port was fixed

PORT=$(kubectl get deployment tuyere-web -n tuyere -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.port}' 2>/dev/null)

if [ "$PORT" = "80" ]; then
    echo "Success: readiness probe targets port 80"
    exit 0
else
    echo "Error: readiness probe port is '$PORT' (expected 80)"
    exit 1
fi
