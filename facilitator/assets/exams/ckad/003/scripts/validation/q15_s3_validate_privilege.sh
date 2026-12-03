#!/bin/bash

# Validate allowPrivilegeEscalation
ESCALATE=$(kubectl get pod jewel-pod -n jewel -o jsonpath='{.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2>/dev/null)
if [ "$ESCALATE" = "false" ]; then
    echo "Success: allowPrivilegeEscalation=false"
    exit 0
else
    echo "Error: allowPrivilegeEscalation is '$ESCALATE' (expected false)"
    exit 1
fi
