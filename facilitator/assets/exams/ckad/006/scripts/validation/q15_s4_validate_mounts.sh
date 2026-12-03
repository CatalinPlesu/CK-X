#!/bin/bash

# Validate BOTH containers mount log-vol at /logs

APP_MOUNT=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.spec.containers[?(@.name=="app")].volumeMounts[?(@.name=="log-vol")].mountPath}' 2>/dev/null)
ADAPTER_MOUNT=$(kubectl get pod log-adapter -n logadapter -o jsonpath='{.spec.containers[?(@.name=="adapter")].volumeMounts[?(@.name=="log-vol")].mountPath}' 2>/dev/null)

APP_MOUNT=${APP_MOUNT%/}
ADAPTER_MOUNT=${ADAPTER_MOUNT%/}

if [ "$APP_MOUNT" = "/logs" ] && [ "$ADAPTER_MOUNT" = "/logs" ]; then
    echo "Success: both containers mount log-vol at /logs"
    exit 0
else
    echo "Error: app mounts log-vol at '$APP_MOUNT', adapter at '$ADAPTER_MOUNT' (both expected /logs)"
    exit 1
fi
