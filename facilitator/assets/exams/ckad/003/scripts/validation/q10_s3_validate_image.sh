#!/bin/bash

# Validate the image update
IMAGE=$(kubectl get deployment prosperity-app -n prosperity -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
if [ "$IMAGE" = "nginx:1.26" ]; then
    echo "Success: image updated to nginx:1.26"
    exit 0
else
    echo "Error: image is $IMAGE (expected nginx:1.26)"
    exit 1
fi
