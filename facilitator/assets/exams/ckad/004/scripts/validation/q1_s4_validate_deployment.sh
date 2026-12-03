#!/bin/bash

# Validate the forge-app deployment image and replica count

if ! kubectl get deployment forge-app -n forge &> /dev/null; then
    echo "Error: Deployment 'forge-app' does not exist in namespace 'forge'"
    exit 1
fi

IMAGE=$(kubectl get deployment forge-app -n forge -o jsonpath='{.spec.template.spec.containers[0].image}')
REPLICAS=$(kubectl get deployment forge-app -n forge -o jsonpath='{.spec.replicas}')

if [ "$IMAGE" = "localhost:5000/forge-server:v1" ] && [ "$REPLICAS" = "2" ]; then
    echo "Success: Deployment uses localhost:5000/forge-server:v1 with 2 replicas"
    exit 0
else
    echo "Error: Deployment image/replicas incorrect (got $IMAGE / $REPLICAS)"
    exit 1
fi
