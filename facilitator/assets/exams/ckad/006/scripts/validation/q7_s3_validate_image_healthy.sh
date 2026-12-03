#!/bin/bash

# Validate the running pods use a working nginx tag (1.25 or 1.26)

IMAGES=$(kubectl get pods -n helm-rescue --field-selector status.phase=Running -o jsonpath='{.items[*].spec.containers[*].image}' 2>/dev/null)

TOTAL=$(printf '%s\n' $IMAGES | grep -c 'nginx:')
GOOD=$(printf '%s\n' $IMAGES | grep -cE '^nginx:1\.(25|26)$')

if [ "$TOTAL" -ge 1 ] && [ "$GOOD" = "$TOTAL" ]; then
    echo "Success: all running pods use a working nginx image ($IMAGES)"
    exit 0
else
    echo "Error: running pod images are '$IMAGES' (expected nginx:1.25 or nginx:1.26)"
    exit 1
fi
