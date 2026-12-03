#!/bin/bash

# Validate the release broken-app exists and its NEWEST revision is deployed

LINE=$(helm list -n helm-rescue 2>/dev/null | grep 'broken-app')

if [ -z "$LINE" ]; then
    echo "Error: helm release 'broken-app' not found in namespace helm-rescue"
    exit 1
fi

HIST=$(helm history broken-app -n helm-rescue 2>/dev/null)
LAST=$(printf '%s\n' "$HIST" | grep -E '^[[:space:]]*[0-9]+[[:space:]]' | tail -n 1)

if [ -z "$LAST" ]; then
    echo "Error: could not read history for release broken-app"
    exit 1
fi

if printf '%s\n' "$LAST" | grep -qw deployed; then
    echo "Success: the newest revision of broken-app is deployed"
    exit 0
else
    echo "Error: newest revision is not deployed (got: $LAST)"
    exit 1
fi
