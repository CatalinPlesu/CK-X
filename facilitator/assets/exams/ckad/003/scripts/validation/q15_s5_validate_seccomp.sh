#!/bin/bash

# Validate seccompProfile
SECCOMP=$(kubectl get pod jewel-pod -n jewel -o jsonpath='{.spec.containers[0].securityContext.seccompProfile.type}' 2>/dev/null)
if [ "$SECCOMP" = "RuntimeDefault" ]; then
    echo "Success: seccompProfile=RuntimeDefault"
    exit 0
else
    echo "Error: seccompProfile is '$SECCOMP' (expected RuntimeDefault)"
    exit 1
fi
