#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: multi-container adapter pattern pod

NS=logadapter

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace logadapter &> /dev/null; then
    kubectl delete namespace logadapter --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace logadapter &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace logadapter

# Workspace for the candidate
mkdir -p /opt/course/15

echo "Setup complete for Question 15: environment ready in namespace 'logadapter'"
exit 0
