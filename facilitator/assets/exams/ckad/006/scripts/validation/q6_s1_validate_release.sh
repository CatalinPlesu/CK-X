#!/bin/bash

# Validate the release web-nginx exists in helm-roll with status deployed

LINE=$(helm list -n helm-roll 2>/dev/null | grep 'web-nginx')

if [ -z "$LINE" ]; then
    echo "Error: helm release 'web-nginx' not found in namespace helm-roll"
    exit 1
fi

if printf '%s\n' "$LINE" | grep -qw deployed; then
    echo "Success: release web-nginx exists with status deployed"
    exit 0
else
    echo "Error: release web-nginx exists but is not deployed (got: $LINE)"
    exit 1
fi
