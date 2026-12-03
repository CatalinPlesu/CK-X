#!/bin/bash

# Validate the POD-LEVEL securityContext sets seccompProfile RuntimeDefault

SECCOMP=$(kubectl get pod secure-worker -n secfix -o jsonpath='{.spec.securityContext.seccompProfile.type}' 2>/dev/null)

if [ "$SECCOMP" = "RuntimeDefault" ]; then
    echo "Success: pod-level securityContext sets seccompProfile RuntimeDefault"
    exit 0
else
    echo "Error: pod-level seccompProfile type is '$SECCOMP' (expected RuntimeDefault on .spec.securityContext)"
    exit 1
fi
