#!/bin/bash

# Validate the serviceAccountToken source sets expirationSeconds 3600

EXP=$(kubectl get pod api-client -n projtoken -o jsonpath='{.spec.volumes[*].projected.sources[*].serviceAccountToken.expirationSeconds}' 2>/dev/null)

if echo "$EXP" | grep -qw '3600'; then
    echo "Success: serviceAccountToken source sets expirationSeconds 3600"
    exit 0
else
    echo "Error: expirationSeconds is '$EXP' (expected 3600)"
    exit 1
fi
