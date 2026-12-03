#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: helm chart from scratch + install

NS=abundance

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace abundance &> /dev/null; then
    kubectl delete namespace abundance --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace abundance &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace abundance

mkdir -p /opt/course/7

echo "Setup complete for Question 7: environment ready in namespace 'abundance'"
exit 0
