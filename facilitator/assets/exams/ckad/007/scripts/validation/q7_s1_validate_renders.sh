#!/bin/bash

# Validate Q7 check 1: kustomize renders AND the two manifests are untouched

if [ ! -f /opt/course/7/kustomization.yaml ]; then
    echo "Error: kustomization.yaml not found at /opt/course/7/kustomization.yaml"
    exit 1
fi

RENDER=$(kubectl kustomize /opt/course/7 2>/dev/null)
if [ $? -ne 0 ] || [ -z "$RENDER" ]; then
    echo "Error: kubectl kustomize /opt/course/7 still fails - the kustomization is not fully repaired"
    exit 1
fi

if [ ! -f /opt/course/7/.baseline-hashes ] || ! sha256sum -c /opt/course/7/.baseline-hashes > /dev/null 2>&1; then
    echo "Error: deployment.yaml or service.yaml was modified - only kustomization.yaml may be fixed"
    exit 1
fi

echo "Success: kustomize /opt/course/7 renders and both manifests are unchanged"
exit 0
