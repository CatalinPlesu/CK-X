#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 16: secret mount + projected serviceaccount token

NS=crown

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace crown &> /dev/null; then
    kubectl delete namespace crown --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace crown &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace crown

mkdir -p /opt/course/16

echo "Setup complete for Question 16: environment ready in namespace 'crown'"
exit 0
