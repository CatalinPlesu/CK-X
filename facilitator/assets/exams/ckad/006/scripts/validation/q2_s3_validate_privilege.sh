#!/bin/bash

# Validate the container-level securityContext sets allowPrivilegeEscalation false

APE=$(kubectl get pod secure-worker -n secfix -o jsonpath='{.spec.containers[*].securityContext.allowPrivilegeEscalation}' 2>/dev/null)

BAD=$(printf '%s\n' $APE | grep -vc '^false$')
TOTAL=$(printf '%s\n' $APE | grep -c '^false$')

if [ "$TOTAL" -ge 1 ] && [ "$BAD" -eq 0 ]; then
    echo "Success: allowPrivilegeEscalation is false on all containers"
    exit 0
else
    echo "Error: allowPrivilegeEscalation is '$APE' (expected false on the container securityContext)"
    exit 1
fi
