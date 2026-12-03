#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: limitrange and resourcequota (spec-only)

NS=dockyard

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace dockyard &> /dev/null; then
    kubectl delete namespace dockyard --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace dockyard &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace dockyard

echo "Setup complete for Question 13: environment ready in namespace 'dockyard'"
exit 0
