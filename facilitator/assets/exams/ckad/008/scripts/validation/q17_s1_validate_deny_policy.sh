#!/bin/bash

# Validate api-deny: selects app=api and denies all ingress + egress.

if ! kubectl get networkpolicy api-deny -n q17 > /dev/null 2>&1; then
    echo "Error: NetworkPolicy api-deny does not exist in namespace q17"
    exit 1
fi

SEL=$(kubectl get networkpolicy api-deny -n q17 -o jsonpath='{.spec.podSelector.matchLabels.app}' 2> /dev/null)
ING=$(kubectl get networkpolicy api-deny -n q17 -o jsonpath='{.spec.ingress}' 2> /dev/null)
EGR=$(kubectl get networkpolicy api-deny -n q17 -o jsonpath='{.spec.egress}' 2> /dev/null)
PIT=$(kubectl get networkpolicy api-deny -n q17 -o jsonpath='{.spec.policyTypes[*]}' 2> /dev/null)

if [ "$SEL" != "api" ]; then
    echo "Error: api-deny podSelector targets '$SEL', expected app=api"
    exit 1
fi
if [ "$ING" != "[]" ] || [ "$EGR" != "[]" ]; then
    echo "Error: api-deny must DENY ALL ingress AND egress (empty rules), got ingress=$ING egress=$EGR"
    exit 1
fi
if ! printf '%s' "$PIT" | grep -qw "Ingress" || ! printf '%s' "$PIT" | grep -qw "Egress"; then
    echo "Error: api-deny policyTypes must include both Ingress and Egress"
    exit 1
fi

echo "Success: api-deny denies all ingress and egress for app=api"
exit 0
