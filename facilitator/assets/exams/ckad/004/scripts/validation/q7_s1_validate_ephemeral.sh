#!/bin/bash

# Validate an ephemeral container was used

EPH=$(kubectl get pod bellows-app -n bellows -o jsonpath='{.spec.ephemeralContainers}' 2>/dev/null)

if [ -n "$EPH" ] && [ "$EPH" != "[]" ]; then
    echo "Success: ephemeral container recorded on bellows-app"
    exit 0
else
    echo "Error: no ephemeral container recorded on bellows-app"
    exit 1
fi
