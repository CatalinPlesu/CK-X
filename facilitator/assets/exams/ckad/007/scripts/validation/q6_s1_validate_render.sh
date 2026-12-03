#!/bin/bash

# Validate Q6 check 1: the prod overlay renders Deployment prod-web and Service prod-web

OVERLAY="/opt/course/6/overlays/prod/kustomization.yaml"

if [ ! -f "$OVERLAY" ]; then
    echo "Error: overlay kustomization.yaml not found at $OVERLAY"
    exit 1
fi

RENDER=$(kubectl kustomize /opt/course/6/overlays/prod 2>/dev/null)
if [ $? -ne 0 ] || [ -z "$RENDER" ]; then
    echo "Error: kubectl kustomize /opt/course/6/overlays/prod fails - the overlay is invalid (check resources: ../../base and the transformer syntax)"
    exit 1
fi

DEPLOY_DOC=$(printf '%s\n' "$RENDER" | awk '/^kind: Deployment/{f=1} f&&/^---$/{exit} f')
SERVICE_DOC=$(printf '%s\n' "$RENDER" | awk '/^kind: Service/{f=1} f&&/^---$/{exit} f')

if ! printf '%s\n' "$DEPLOY_DOC" | grep -q 'name: prod-web'; then
    echo "Error: the rendered Deployment is not named prod-web (namePrefix prod- missing)"
    exit 1
fi

if ! printf '%s\n' "$SERVICE_DOC" | grep -q 'name: prod-web'; then
    echo "Error: the rendered Service is not named prod-web (namePrefix prod- missing)"
    exit 1
fi

echo "Success: the overlay renders Deployment prod-web and Service prod-web"
exit 0
