#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: full security context pod

NS=galley

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace galley &> /dev/null; then
    kubectl delete namespace galley --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace galley &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace galley

# Workspace for the candidate's pod manifest
mkdir -p /opt/course/9

echo "Setup complete for Question 9: environment ready in namespace 'galley'"
exit 0
