#!/bin/bash

# Validate an ephemeral container was used
EPH=$(kubectl get pod silver-app -n silver -o jsonpath='{.spec.ephemeralContainers}' 2>/dev/null)
if [ -n "$EPH" ] && [ "$EPH" != "[]" ]; then
    echo "Success: ephemeral container used on silver-app"
    exit 0
else
    echo "Error: no ephemeral container recorded on silver-app"
    exit 1
fi
