#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: complete security context drill

NS=ingot

# Workspace for the candidate's pod manifest
mkdir -p /opt/course/9

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace ingot &> /dev/null; then
    kubectl delete namespace ingot --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace ingot &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace ingot

echo "Setup complete for Question 9: empty namespace 'ingot' ready"
exit 0
