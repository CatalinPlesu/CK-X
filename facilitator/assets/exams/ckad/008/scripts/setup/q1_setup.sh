#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 1: core pod with env var + dry-run YAML deliverable

NS=q01

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# Candidate workspace
rm -rf /opt/course/1
mkdir -p /opt/course/1/out

echo "Setup complete for Question 1: environment ready in namespace 'q01'"
exit 0
