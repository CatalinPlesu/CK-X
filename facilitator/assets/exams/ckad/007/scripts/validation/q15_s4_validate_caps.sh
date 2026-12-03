#!/bin/bash

# Validate capabilities drop contains ALL (container-level preferred, pod-level accepted)

DROP=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.containers[*].securityContext.capabilities.drop[*]}' 2>/dev/null)

if ! printf '%s' "$DROP" | grep -qw 'ALL'; then
    DROP=$(kubectl get deployment locked -n q15 -o jsonpath='{.spec.template.spec.securityContext.capabilities.drop[*]}' 2>/dev/null)
fi

if printf '%s' "$DROP" | grep -qw 'ALL'; then
    echo "Success: capabilities drop includes ALL"
    exit 0
else
    echo "Error: capabilities.drop is '$DROP' (expected ALL on the pod or container)"
    exit 1
fi
