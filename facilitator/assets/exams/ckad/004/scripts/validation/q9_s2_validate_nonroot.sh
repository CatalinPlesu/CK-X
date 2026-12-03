#!/bin/bash

# Validate pod-level non-root settings

RUN_AS_USER=$(kubectl get pod guard-pod -n ingot -o jsonpath='{.spec.securityContext.runAsUser}' 2>/dev/null)
NONROOT=$(kubectl get pod guard-pod -n ingot -o jsonpath='{.spec.securityContext.runAsNonRoot}' 2>/dev/null)

if [ "$RUN_AS_USER" = "10000" ] && [ "$NONROOT" = "true" ]; then
    echo "Success: runs as uid 10000 with runAsNonRoot"
    exit 0
else
    echo "Error: runAsUser='$RUN_AS_USER' runAsNonRoot='$NONROOT' (expected 10000/true)"
    exit 1
fi
