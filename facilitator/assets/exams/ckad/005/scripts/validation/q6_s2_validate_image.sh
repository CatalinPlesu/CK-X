#!/bin/bash

# Validate the running pods use image nginx:1.27 (the last good revision's image)

DEPLOY_IMAGE=$(kubectl get deployment regatta-app -n regatta -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
POD_LINES=$(kubectl get pods -n regatta -l app=regatta-app -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}{"|"}{.status.phase}{"|"}{.spec.containers[0].image}{"\n"}{end}' 2>/dev/null)

# Only count live (non-terminating) pods, and every one of them must run nginx:1.27
RUNNING=$(printf '%s\n' "$POD_LINES" | awk -F'|' '$1=="" && $2=="Running"' | wc -l)
WRONG_IMAGE=$(printf '%s\n' "$POD_LINES" | awk -F'|' '$1=="" && $2=="Running" && $3!="nginx:1.27"' | wc -l)

if [ "$DEPLOY_IMAGE" = "nginx:1.27" ] && [ "$RUNNING" -ge 1 ] 2>/dev/null && [ "$WRONG_IMAGE" -eq 0 ] 2>/dev/null; then
    echo "Success: running pods use image nginx:1.27"
    exit 0
else
    echo "Error: expected nginx:1.27 everywhere (deployment image: $DEPLOY_IMAGE, running pods: $RUNNING, running pods on a wrong image: $WRONG_IMAGE)"
    exit 1
fi
