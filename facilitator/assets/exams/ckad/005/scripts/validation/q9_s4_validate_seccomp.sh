#!/bin/bash

# Validate the seccomp profile (container-level preferred, pod-level accepted)

SECCOMP=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.containers[*].securityContext.seccompProfile.type}' 2>/dev/null)

if [ "$SECCOMP" != "RuntimeDefault" ]; then
    SECCOMP=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.securityContext.seccompProfile.type}' 2>/dev/null)
fi

if [ "$SECCOMP" = "RuntimeDefault" ]; then
    echo "Success: seccompProfile RuntimeDefault is set"
    exit 0
else
    echo "Error: seccompProfile.type is '$SECCOMP' (expected RuntimeDefault)"
    exit 1
fi
