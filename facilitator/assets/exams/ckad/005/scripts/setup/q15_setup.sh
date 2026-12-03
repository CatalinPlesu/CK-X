#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: sidecar + adapter pattern pod

NS=skiff

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace skiff &> /dev/null; then
    kubectl delete namespace skiff --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace skiff &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace skiff

echo "Setup complete for Question 15: environment ready in namespace 'skiff'"
exit 0
