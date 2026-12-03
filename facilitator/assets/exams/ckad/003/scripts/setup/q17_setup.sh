#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 17: limitrange and resourcequota

NS=throne

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace throne &> /dev/null; then
    kubectl delete namespace throne --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace throne &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace throne

mkdir -p /opt/course/17

echo "Setup complete for Question 17: environment ready in namespace 'throne'"
exit 0
