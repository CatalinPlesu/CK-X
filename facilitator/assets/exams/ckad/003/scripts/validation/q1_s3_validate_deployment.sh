#!/bin/bash

# Validate the fortune-app deployment image and replica count

if ! kubectl get deployment fortune-app -n fortune &> /dev/null; then
    echo "Error: Deployment 'fortune-app' does not exist in namespace 'fortune'"
    exit 1
fi

IMAGE=$(kubectl get deployment fortune-app -n fortune -o jsonpath='{.spec.template.spec.containers[0].image}')
REPLICAS=$(kubectl get deployment fortune-app -n fortune -o jsonpath='{.spec.replicas}')

if [ "$IMAGE" = "localhost:5000/fortune-app:v1" ] && [ "$REPLICAS" = "2" ]; then
    echo "Success: Deployment uses localhost:5000/fortune-app:v1 with 2 replicas"
    exit 0
else
    echo "Error: Deployment image/replicas incorrect (got $IMAGE / $REPLICAS)"
    exit 1
fi
