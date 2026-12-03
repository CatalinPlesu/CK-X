#!/bin/bash

# Validate allowPrivilegeEscalation: false (container-level preferred, pod-level accepted)

APE=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.allowPrivilegeEscalation}' 2>/dev/null)

if ! printf '%s' "$APE" | grep -qw 'false'; then
    APE=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.securityContext.allowPrivilegeEscalation}' 2>/dev/null)
fi

if printf '%s' "$APE" | grep -qw 'false'; then
    echo "Success: allowPrivilegeEscalation is false"
    exit 0
else
    echo "Error: allowPrivilegeEscalation is '$APE' (expected false on the pod or container)"
    exit 1
fi
