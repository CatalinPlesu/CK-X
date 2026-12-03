#!/bin/bash

# Validate the overlay file drives the change through kustomize, not a manual edit

OVERLAY="/opt/course/8/prod/kustomization.yaml"

if [ ! -f "$OVERLAY" ]; then
    echo "Error: $OVERLAY not found"
    exit 1
fi

if grep -qE 'newTag|images:' "$OVERLAY"; then
    echo "Success: prod overlay contains an images transformer"
    exit 0
else
    echo "Error: prod overlay has no images transformer (newTag)"
    exit 1
fi
