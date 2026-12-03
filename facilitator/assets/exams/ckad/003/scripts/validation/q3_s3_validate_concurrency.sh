#!/bin/bash

# Validate concurrencyPolicy
POLICY=$(kubectl get cronjob treasure-backup -n treasure -o jsonpath='{.spec.concurrencyPolicy}' 2>/dev/null)
if [ "$POLICY" = "Forbid" ]; then
    echo "Success: concurrencyPolicy is Forbid"
    exit 0
else
    echo "Error: concurrencyPolicy is '$POLICY' (expected Forbid)"
    exit 1
fi
