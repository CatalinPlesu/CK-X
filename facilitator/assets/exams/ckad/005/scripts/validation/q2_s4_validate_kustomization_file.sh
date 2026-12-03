#!/bin/bash

# Validate that /opt/course/2/kustomization.yaml exists and declares both generators

KUSTOMIZATION="/opt/course/2/kustomization.yaml"

if [ ! -f "$KUSTOMIZATION" ]; then
    echo "Error: kustomization.yaml not found at $KUSTOMIZATION"
    exit 1
fi

if grep -q 'configMapGenerator' "$KUSTOMIZATION" && grep -q 'secretGenerator' "$KUSTOMIZATION"; then
    echo "Success: kustomization.yaml declares both configMapGenerator and secretGenerator"
    exit 0
else
    echo "Error: kustomization.yaml must declare both configMapGenerator and secretGenerator"
    exit 1
fi
