#!/bin/bash

# Validate the image tag
DEPLOY=$(kubectl get deployment -n abundance -l "app.kubernetes.io/instance=abundance-app" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -z "$DEPLOY" ]; then
    echo "Error: no deployment found for release 'abundance-app'"
    exit 1
fi
IMAGE=$(kubectl get deployment "$DEPLOY" -n abundance -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
if [[ "$IMAGE" == *"alpine"* ]]; then
    echo "Success: image tag is alpine ($IMAGE)"
    exit 0
else
    echo "Error: image is $IMAGE (tag must be alpine)"
    exit 1
fi
