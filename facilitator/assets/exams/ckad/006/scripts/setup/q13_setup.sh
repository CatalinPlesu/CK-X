#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: LimitRange + ResourceQuota + conforming pod

NS=quota-ns

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace quota-ns &> /dev/null; then
    kubectl delete namespace quota-ns --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace quota-ns &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace quota-ns

# Workspace for the candidate
mkdir -p /opt/course/13

echo "Setup complete for Question 13: environment ready in namespace 'quota-ns'"
exit 0
