#!/bin/bash

# Validate seccompProfile type RuntimeDefault (container-level preferred, pod-level accepted)

SECCOMP=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.seccompProfile.type}' 2>/dev/null)

if [ "$SECCOMP" != "RuntimeDefault" ]; then
    SECCOMP=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.securityContext.seccompProfile.type}' 2>/dev/null)
fi

if [ "$SECCOMP" = "RuntimeDefault" ]; then
    echo "Success: seccompProfile RuntimeDefault is set"
    exit 0
else
    echo "Error: seccompProfile.type is '$SECCOMP' (expected RuntimeDefault on the pod or container)"
    exit 1
fi
