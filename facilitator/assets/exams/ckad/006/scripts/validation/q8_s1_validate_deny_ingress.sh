#!/bin/bash

# Validate the default-deny-ingress policy: empty podSelector, Ingress type, no rules

NP=default-deny-ingress

if ! kubectl get networkpolicy $NP -n netpol-ns &> /dev/null; then
    echo "Error: NetworkPolicy '$NP' does not exist in namespace netpol-ns"
    exit 1
fi

MATCHLABELS=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.podSelector.matchLabels}' 2>/dev/null)
MATCHEXPR=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.podSelector.matchExpressions}' 2>/dev/null)
TYPES=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.policyTypes}' 2>/dev/null)
INGRESS=$(kubectl get networkpolicy $NP -n netpol-ns -o jsonpath='{.spec.ingress}' 2>/dev/null)

if [ -z "$MATCHLABELS" ] && [ -z "$MATCHEXPR" ] && echo "$TYPES" | grep -q 'Ingress' && [ -z "$INGRESS" ]; then
    echo "Success: default-deny-ingress selects every pod and blocks all ingress"
    exit 0
else
    echo "Error: $NP is not a default-deny (needs empty podSelector, policyTypes Ingress, no ingress rules)"
    exit 1
fi
