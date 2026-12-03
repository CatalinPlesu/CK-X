#!/bin/bash

# Validate the seccomp profile

SECCOMP=$(kubectl get pod guard-pod -n ingot -o jsonpath='{.spec.containers[0].securityContext.seccompProfile.type}' 2>/dev/null)

if [ "$SECCOMP" = "RuntimeDefault" ]; then
    echo "Success: seccompProfile RuntimeDefault is set"
    exit 0
else
    echo "Error: seccompProfile.type is '$SECCOMP' (expected RuntimeDefault)"
    exit 1
fi
