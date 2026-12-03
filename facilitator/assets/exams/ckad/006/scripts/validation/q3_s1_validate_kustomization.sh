#!/bin/bash

# Validate kustomization.yaml exists and declares BOTH generators

KFILE="/opt/course/3/kustomization.yaml"

if [ ! -f "$KFILE" ]; then
    echo "Error: kustomization.yaml not found at $KFILE"
    exit 1
fi

if grep -q '^configMapGenerator:' "$KFILE" && grep -q '^secretGenerator:' "$KFILE"; then
    echo "Success: kustomization.yaml declares configMapGenerator and secretGenerator"
    exit 0
else
    echo "Error: kustomization.yaml must declare a configMapGenerator AND a secretGenerator"
    exit 1
fi
