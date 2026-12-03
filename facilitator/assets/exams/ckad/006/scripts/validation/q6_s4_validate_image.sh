#!/bin/bash

# Validate the running pods use the nginx:1.26 image (the revision 2 image)

IMAGES=$(kubectl get pods -n helm-roll --field-selector status.phase=Running -o jsonpath='{.items[*].spec.containers[*].image}' 2>/dev/null)

TOTAL=$(printf '%s\n' $IMAGES | grep -c 'nginx:')
GOOD=$(printf '%s\n' $IMAGES | grep -c '^nginx:1.26$')

if [ "$TOTAL" -ge 1 ] && [ "$GOOD" = "$TOTAL" ]; then
    echo "Success: all running pods use nginx:1.26"
    exit 0
else
    echo "Error: running pod images are '$IMAGES' (expected nginx:1.26)"
    exit 1
fi
