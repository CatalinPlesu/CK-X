#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 18: network policy default deny + ingress allow

NS=merchant

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace merchant &> /dev/null; then
    kubectl delete namespace merchant --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace merchant &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace merchant

mkdir -p /opt/course/18

echo "Setup complete for Question 18: environment ready in namespace 'merchant'"
exit 0
