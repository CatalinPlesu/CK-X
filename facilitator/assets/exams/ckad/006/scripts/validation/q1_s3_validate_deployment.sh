#!/bin/bash

# Validate the Deployment app-deploy exists with the right image and replica count

if ! kubectl get deployment app-deploy -n registry &> /dev/null; then
    echo "Error: Deployment 'app-deploy' does not exist in namespace registry"
    exit 1
fi

IMAGE=$(kubectl get deployment app-deploy -n registry -o jsonpath='{.spec.template.spec.containers[*].image}' 2>/dev/null)
REPLICAS=$(kubectl get deployment app-deploy -n registry -o jsonpath='{.spec.replicas}' 2>/dev/null)

if [ "$IMAGE" = "localhost:5000/myapp:v1" ] && [ "$REPLICAS" = "2" ]; then
    echo "Success: Deployment app-deploy uses localhost:5000/myapp:v1 with 2 replicas"
    exit 0
else
    echo "Error: app-deploy image='$IMAGE' replicas='$REPLICAS' (expected localhost:5000/myapp:v1 / 2)"
    exit 1
fi
