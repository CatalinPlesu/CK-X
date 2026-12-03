#!/bin/bash

# Validate the JSON6902 patch landed: Service port 8080 -> targetPort 80.

if ! kubectl get service prod-web -n q05 > /dev/null 2>&1; then
    echo "Error: Service prod-web not found in q05"
    exit 1
fi

PORT=$(kubectl get service prod-web -n q05 -o jsonpath='{.spec.ports[0].port}' 2> /dev/null)
TPORT=$(kubectl get service prod-web -n q05 -o jsonpath='{.spec.ports[0].targetPort}' 2> /dev/null)

if [ "$PORT" != "8080" ]; then
    echo "Error: Service port is '$PORT' - the JSON6902 patch must set it to 8080"
    exit 1
fi
if [ "$TPORT" != "80" ]; then
    echo "Error: Service targetPort is '$TPORT', expected 80"
    exit 1
fi

echo "Success: Service prod-web serves on 8080 -> targetPort 80 (JSON6902 patch applied)"
exit 0
