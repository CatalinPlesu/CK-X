#!/bin/bash

# Validate the images transformer updated the tag

IMAGE=$(kubectl get deployment ember-app -n ember -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)

if [ "$IMAGE" = "nginx:1.27" ]; then
    echo "Success: deployment image is nginx:1.27"
    exit 0
else
    echo "Error: deployment image is '$IMAGE' (expected nginx:1.27)"
    exit 1
fi
