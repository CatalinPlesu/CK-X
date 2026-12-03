#!/bin/bash

# Validate the ResourceQuota quota-pods caps pods at 5

HARD=$(kubectl get resourcequota quota-pods -n quota-ns -o jsonpath='{.status.hard.pods}' 2>/dev/null)
[ -z "$HARD" ] && HARD=$(kubectl get resourcequota quota-pods -n quota-ns -o jsonpath='{.spec.hard.pods}' 2>/dev/null)

if [ "$HARD" = "5" ]; then
    echo "Success: ResourceQuota quota-pods hard.pods is 5"
    exit 0
else
    echo "Error: ResourceQuota quota-pods hard.pods is '$HARD' (expected 5)"
    exit 1
fi
