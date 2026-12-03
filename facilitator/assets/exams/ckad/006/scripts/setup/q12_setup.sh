#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: projected serviceaccount token with a custom audience

NS=projtoken

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace projtoken &> /dev/null; then
    kubectl delete namespace projtoken --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace projtoken &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace projtoken

# Workspace for the candidate
mkdir -p /opt/course/12

echo "Setup complete for Question 12: environment ready in namespace 'projtoken'"
exit 0
