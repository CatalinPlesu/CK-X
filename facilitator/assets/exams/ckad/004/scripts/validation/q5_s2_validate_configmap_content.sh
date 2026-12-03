#!/bin/bash

# Validate the generated ConfigMap carries the app.properties content

CM_NAME=$(kubectl get configmaps -n temper -o name 2>/dev/null | grep '^configmap/forge-config-' | head -1 | cut -d/ -f2)

if [ -z "$CM_NAME" ]; then
    echo "Error: no generated forge-config ConfigMap found"
    exit 1
fi

CONTENT=$(kubectl get configmap "$CM_NAME" -n temper -o jsonpath='{.data.app\.properties}' 2>/dev/null)

if echo "$CONTENT" | grep -q 'mode=pro'; then
    echo "Success: ConfigMap contains mode=pro"
    exit 0
else
    echo "Error: ConfigMap app.properties content is '$CONTENT' (expected mode=pro)"
    exit 1
fi
