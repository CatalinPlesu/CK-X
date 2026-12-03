#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: Job with init container and retry policy

NS=gold

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace gold &> /dev/null; then
    kubectl delete namespace gold --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace gold &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace gold

mkdir -p /opt/course/2

echo "Setup complete for Question 2: environment ready in namespace 'gold'"
exit 0
