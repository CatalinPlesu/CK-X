#!/bin/bash

# Validate Deployment 'app' in q12: 2 ready replicas running localhost:5000/q12/app:v1

if ! kubectl get deployment app -n q12 > /dev/null 2>&1; then
    echo "Error: Deployment 'app' does not exist in namespace q12"
    exit 1
fi

IMAGE=$(kubectl get deployment app -n q12 -o jsonpath='{.spec.template.spec.containers[*].image}' 2>/dev/null)
if ! printf '%s' "$IMAGE" | grep -qw 'localhost:5000/q12/app:v1'; then
    echo "Error: Deployment app uses image '$IMAGE'; expected localhost:5000/q12/app:v1"
    exit 1
fi

READY=""
for i in $(seq 1 10); do
    READY=$(kubectl get deployment app -n q12 -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
    [ "$READY" = "2" ] && break
    sleep 3
done

if [ "$READY" = "2" ]; then
    echo "Success: Deployment app has 2 ready replicas on localhost:5000/q12/app:v1"
    exit 0
else
    echo "Error: Deployment app has '$READY' ready replicas; expected 2 (check the deployment status)"
    exit 1
fi
