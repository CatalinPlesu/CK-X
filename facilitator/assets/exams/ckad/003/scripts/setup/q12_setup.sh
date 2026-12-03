#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: probes on a fresh pod

NS=mint

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace mint &> /dev/null; then
    kubectl delete namespace mint --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace mint &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace mint

mkdir -p /opt/course/12

echo "Setup complete for Question 12: environment ready in namespace 'mint'"
exit 0
