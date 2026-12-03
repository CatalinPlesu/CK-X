#!/bin/bash

# Validate a default-deny ingress policy exists (empty podSelector,
# policyTypes includes Ingress, no ingress rules)

FOUND=""
for p in $(kubectl get networkpolicies -n anvil -o name 2>/dev/null); do
    SEL=$(kubectl get "$p" -n anvil -o jsonpath='{.spec.podSelector.matchLabels}' 2>/dev/null)
    TYPES=$(kubectl get "$p" -n anvil -o jsonpath='{.spec.policyTypes}' 2>/dev/null)
    INGRESS=$(kubectl get "$p" -n anvil -o jsonpath='{.spec.ingress}' 2>/dev/null)
    if [ -z "$SEL" ] && echo "$TYPES" | grep -q 'Ingress' && [ -z "$INGRESS" ]; then
        FOUND=1
        break
    fi
done

if [ -n "$FOUND" ]; then
    echo "Success: default-deny ingress policy exists"
    exit 0
else
    echo "Error: no default-deny ingress policy found (needs empty podSelector and no ingress rules)"
    exit 1
fi
