#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 17: fresh namespace only - the candidate builds the SA,
# Role, RoleBinding and the projected-token pod themselves.

NS=q17

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q17 &> /dev/null; then
    kubectl delete namespace q17 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q17 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q17

# Candidate workspace
mkdir -p /opt/course/17

echo "Setup complete for Question 17: environment ready in namespace 'q17'"
exit 0
