#!/bin/bash

# Validate a container mounts the token volume at /var/run/secrets/tokens

MOUNTS=$(kubectl get pod api-client -n projtoken -o jsonpath='{.spec.containers[*].volumeMounts[*].mountPath}' 2>/dev/null)

if echo "$MOUNTS" | grep -qw '/var/run/secrets/tokens'; then
    echo "Success: container mounts the token volume at /var/run/secrets/tokens"
    exit 0
else
    echo "Error: no volumeMount at /var/run/secrets/tokens (got: '$MOUNTS')"
    exit 1
fi
