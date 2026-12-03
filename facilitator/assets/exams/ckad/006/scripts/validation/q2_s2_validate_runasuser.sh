#!/bin/bash

# Validate the POD-LEVEL securityContext sets runAsUser 1000

USER=$(kubectl get pod secure-worker -n secfix -o jsonpath='{.spec.securityContext.runAsUser}' 2>/dev/null)

if [ "$USER" = "1000" ]; then
    echo "Success: pod-level securityContext sets runAsUser 1000"
    exit 0
else
    echo "Error: pod-level runAsUser is '$USER' (expected 1000 on .spec.securityContext)"
    exit 1
fi
