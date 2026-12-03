#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: security context pod

NS=jewel

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace jewel &> /dev/null; then
    kubectl delete namespace jewel --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace jewel &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace jewel

mkdir -p /opt/course/15

echo "Setup complete for Question 15: environment ready in namespace 'jewel'"
exit 0
