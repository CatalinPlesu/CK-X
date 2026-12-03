#!/bin/bash

# Validate capabilities drop ALL and add NET_BIND_SERVICE

DROPS=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.containers[*].securityContext.capabilities.drop[*]}' 2>/dev/null)
ADDS=$(kubectl get pod galley-pod -n galley -o jsonpath='{.spec.containers[*].securityContext.capabilities.add[*]}' 2>/dev/null)

if echo "$DROPS" | grep -qw 'ALL' && echo "$ADDS" | grep -qw 'NET_BIND_SERVICE'; then
    echo "Success: capabilities drop ALL and add NET_BIND_SERVICE"
    exit 0
else
    echo "Error: capabilities drop is '$DROPS' add is '$ADDS' (expected ALL / NET_BIND_SERVICE)"
    exit 1
fi
