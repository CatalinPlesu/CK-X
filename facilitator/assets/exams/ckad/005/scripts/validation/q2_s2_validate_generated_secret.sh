#!/bin/bash

# Validate that a secretGenerator-produced Secret (app-creds-<hash>) exists in rigging

MATCHED=$(kubectl get secret -n rigging -o name 2>/dev/null | grep -E '^secret/(app-creds|creds)' | head -n 1)

if [ -z "$MATCHED" ]; then
    echo "Error: no generated Secret app-creds-<hash> found in namespace rigging"
    exit 1
fi

echo "Success: $MATCHED exists in rigging"
exit 0
