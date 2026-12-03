#!/bin/bash

# Validate an ephemeral busybox container was (or had been) attached to shellless-app.
# .spec.ephemeralContainers persists even after the ephemeral container exits,
# so a completed debug run still passes.

IMAGES=$(kubectl get pod shellless-app -n ephemeral -o jsonpath='{.spec.ephemeralContainers[*].image}' 2>/dev/null)

if echo "$IMAGES" | grep -q 'busybox'; then
    echo "Success: shellless-app has an ephemeral container with a busybox image"
    exit 0
else
    echo "Error: no ephemeral busybox container on shellless-app (got images: '$IMAGES')"
    exit 1
fi
