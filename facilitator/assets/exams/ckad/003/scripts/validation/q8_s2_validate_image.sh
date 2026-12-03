#!/bin/bash

# Validate the patched image
IMAGE=$(kubectl get deployment my-app -n grain -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
if [ "$IMAGE" = "nginx:1.27" ]; then
    echo "Success: image patched to nginx:1.27"
    exit 0
else
    echo "Error: image is $IMAGE (expected nginx:1.27)"
    exit 1
fi
