#!/bin/bash

# Validate a default-deny-all ingress policy: selects ALL pods, denies ALL ingress

if ! kubectl get networkpolicy deny-all -n harbor > /dev/null 2>&1; then
    echo "Error: NetworkPolicy 'deny-all' missing in namespace 'harbor'"
    exit 1
fi

POLICY_TYPES=$(kubectl get networkpolicy deny-all -n harbor -o jsonpath='{.spec.policyTypes}' 2>/dev/null)
MATCH_LABELS=$(kubectl get networkpolicy deny-all -n harbor -o jsonpath='{.spec.podSelector.matchLabels}' 2>/dev/null)
MATCH_EXPR=$(kubectl get networkpolicy deny-all -n harbor -o jsonpath='{.spec.podSelector.matchExpressions}' 2>/dev/null)
INGRESS=$(kubectl get networkpolicy deny-all -n harbor -o jsonpath='{.spec.ingress[*]}' 2>/dev/null)

if printf '%s' "$POLICY_TYPES" | grep -qw Ingress \
    && [ -z "$MATCH_LABELS" ] && [ -z "$MATCH_EXPR" ] \
    && [ -z "$INGRESS" ]; then
    echo "Success: deny-all selects all pods and denies all ingress"
    exit 0
else
    echo "Error: deny-all is not a proper default-deny (policyTypes: $POLICY_TYPES, selector labels: $MATCH_LABELS, selector expressions: $MATCH_EXPR, ingress rules: $INGRESS)"
    exit 1
fi
