#!/bin/bash

# Validate the POD-LEVEL securityContext sets runAsNonRoot true

if ! kubectl get pod secure-worker -n secfix &> /dev/null; then
    echo "Error: Pod 'secure-worker' does not exist in namespace secfix"
    exit 1
fi

NONROOT=$(kubectl get pod secure-worker -n secfix -o jsonpath='{.spec.securityContext.runAsNonRoot}' 2>/dev/null)

if [ "$NONROOT" = "true" ]; then
    echo "Success: pod-level securityContext sets runAsNonRoot true"
    exit 0
else
    echo "Error: pod-level runAsNonRoot is '$NONROOT' (expected true on .spec.securityContext)"
    exit 1
fi
