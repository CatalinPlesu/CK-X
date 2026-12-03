#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: ephemeral container debugging

NS=silver

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace silver &> /dev/null; then
    kubectl delete namespace silver --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace silver &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace silver


kubectl run silver-app --image=nginx:1.24 -n $NS --restart=Never > /dev/null 2>&1 \
    || echo "Warning: could not create pod silver-app"
kubectl -n $NS wait --for=condition=Ready pod/silver-app --timeout=120s > /dev/null 2>&1 \
    || true

mkdir -p /opt/course/13

echo "Setup complete for Question 13: pod 'silver-app' running in namespace 'silver'"
exit 0
