#!/bin/bash

# Validate runAsUser 10000 with runAsNonRoot true (pod-level preferred, container-level accepted)

RUN_AS_USER=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.securityContext.runAsUser}' 2>/dev/null)
NONROOT=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.securityContext.runAsNonRoot}' 2>/dev/null)

if [ -z "$RUN_AS_USER" ] || [ -z "$NONROOT" ]; then
    RUN_AS_USER=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.containers[*].securityContext.runAsUser}' 2>/dev/null)
    NONROOT=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.containers[*].securityContext.runAsNonRoot}' 2>/dev/null)
fi

if [ "$RUN_AS_USER" = "10000" ] && [ "$NONROOT" = "true" ]; then
    echo "Success: runs as uid 10000 with runAsNonRoot"
    exit 0
else
    echo "Error: runAsUser='$RUN_AS_USER' runAsNonRoot='$NONROOT' (expected 10000/true)"
    exit 1
fi
