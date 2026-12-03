#!/bin/bash

# Validate the soft taint tier=frontend:PreferNoSchedule.

NODE=$(kubectl get nodes --no-headers 2> /dev/null | awk '/Ready/{print $1; exit}')
FOUND=$(kubectl get node "$NODE" -o jsonpath='{.spec.taints[*].key}={.spec.taints[*].value}:{.spec.taints[*].effect}' 2> /dev/null)
if ! printf '%s' "$FOUND" | grep -q "tier=frontend:PreferNoSchedule"; then
    echo "Error: node $NODE lacks the taint tier=frontend:PreferNoSchedule (taints: $FOUND)"
    exit 1
fi

echo "Success: node $NODE carries taint tier=frontend:PreferNoSchedule"
exit 0
