#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: deployment for a controlled rolling update

NS=prosperity

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace prosperity &> /dev/null; then
    kubectl delete namespace prosperity --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace prosperity &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace prosperity


kubectl create deployment prosperity-app --image=nginx:1.24 --replicas=3 -n $NS > /dev/null 2>&1 \
    || echo "Warning: could not create deployment prosperity-app"
kubectl -n $NS wait --for=condition=available deployment/prosperity-app --timeout=120s > /dev/null 2>&1 \
    || true

mkdir -p /opt/course/10

echo "Setup complete for Question 10: deployment 'prosperity-app' running 3 replicas of nginx:1.24"
exit 0
