#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: RBAC serviceaccount, role, rolebinding

NS=silk

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace silk &> /dev/null; then
    kubectl delete namespace silk --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace silk &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace silk

mkdir -p /opt/course/14

echo "Setup complete for Question 14: environment ready in namespace 'silk'"
exit 0
