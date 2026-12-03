#!/bin/bash

# Validate container-level privilege escalation is off

APE=$(kubectl get pod guard-pod -n ingot -o jsonpath='{.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2>/dev/null)

if [ "$APE" = "false" ]; then
    echo "Success: allowPrivilegeEscalation is false"
    exit 0
else
    echo "Error: allowPrivilegeEscalation is '$APE' (expected false)"
    exit 1
fi
