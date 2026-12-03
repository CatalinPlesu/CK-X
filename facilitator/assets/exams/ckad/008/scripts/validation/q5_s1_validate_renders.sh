#!/bin/bash

# Validate the prod overlay renders without errors and carries the prefix.

if ! OUT=$(kubectl kustomize /opt/course/5/overlays/prod 2> /dev/null); then
    echo "Error: kubectl kustomize /opt/course/5/overlays/prod fails - fix the overlay first"
    exit 1
fi

if ! printf '%s' "$OUT" | grep -q "name: prod-web"; then
    echo "Error: the rendered output has no prod-prefixed objects (expected Deployment prod-web and Service prod-web)"
    exit 1
fi

if ! printf '%s' "$OUT" | grep -qE "kind: (Deployment|Service)"; then
    echo "Error: the rendered output is missing the Deployment or the Service"
    exit 1
fi

echo "Success: overlay renders Deployment prod-web and Service prod-web"
exit 0
