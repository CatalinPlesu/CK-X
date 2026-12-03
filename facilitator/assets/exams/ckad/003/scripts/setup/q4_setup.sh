#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: sidecar adapter pattern with emptyDir

NS=harvest

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace harvest &> /dev/null; then
    kubectl delete namespace harvest --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace harvest &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace harvest

mkdir -p /opt/course/4

echo "Setup complete for Question 4: environment ready in namespace 'harvest'"
exit 0
