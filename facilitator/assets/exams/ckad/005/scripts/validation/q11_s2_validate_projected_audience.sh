#!/bin/bash

# Validate a projected serviceAccountToken volume with audience compass-aud and expirationSeconds 3600

AUD=$(kubectl get pod compass-pod -n compass -o jsonpath='{.spec.volumes[*].projected.sources[*].serviceAccountToken.audience}' 2>/dev/null)
EXP=$(kubectl get pod compass-pod -n compass -o jsonpath='{.spec.volumes[*].projected.sources[*].serviceAccountToken.expirationSeconds}' 2>/dev/null)

if echo "$AUD" | grep -qw 'compass-aud' && echo "$EXP" | grep -qw '3600'; then
    echo "Success: projected SA token with audience compass-aud and expirationSeconds 3600"
    exit 0
else
    echo "Error: audience='$AUD' expirationSeconds='$EXP' (expected compass-aud / 3600)"
    exit 1
fi
