#!/bin/bash

# Validate Q8 check 2 (gate): kubectl kustomize /opt/course/8 succeeds

if [ ! -f /opt/course/8/kustomization.yaml ]; then
    echo "Error: kustomization.yaml not found at /opt/course/8/kustomization.yaml"
    exit 1
fi

if [ ! -s /opt/course/8/base/all.yaml ]; then
    echo "Error: base/all.yaml is missing - the kustomization has nothing to build on (run the helm template command first)"
    exit 1
fi

ERR=$(kubectl kustomize /opt/course/8 2>&1 >/dev/null)
if ! kubectl kustomize /opt/course/8 > /dev/null 2>&1; then
    echo "Error: kubectl kustomize /opt/course/8 fails - kustomization.yaml or base/all.yaml is broken: $(printf '%s' "$ERR" | head -1)"
    exit 1
fi

RENDER=$(kubectl kustomize /opt/course/8 2>/dev/null)
if ! printf '%s\n' "$RENDER" | grep -q 'name: legacy-webchart'; then
    echo "Error: the kustomize render does not contain the legacy-webchart objects"
    exit 1
fi

echo "Success: kubectl kustomize /opt/course/8 renders the legacy-webchart stack"
exit 0
