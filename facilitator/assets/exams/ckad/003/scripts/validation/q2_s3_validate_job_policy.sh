#!/bin/bash

# Validate backoffLimit and activeDeadlineSeconds
BACKOFF=$(kubectl get job gold-miner -n gold -o jsonpath='{.spec.backoffLimit}' 2>/dev/null)
DEADLINE=$(kubectl get job gold-miner -n gold -o jsonpath='{.spec.activeDeadlineSeconds}' 2>/dev/null)
if [ "$BACKOFF" = "3" ] && [ "$DEADLINE" = "60" ]; then
    echo "Success: backoffLimit=3 and activeDeadlineSeconds=60"
    exit 0
else
    echo "Error: backoffLimit/activeDeadlineSeconds incorrect (got $BACKOFF / $DEADLINE)"
    exit 1
fi
