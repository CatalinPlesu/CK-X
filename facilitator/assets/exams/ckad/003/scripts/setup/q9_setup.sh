#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 9: kustomize configmap and secret generators

NS=coin

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace coin &> /dev/null; then
    kubectl delete namespace coin --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace coin &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace coin

mkdir -p /opt/course/9

echo "Setup complete for Question 9: environment ready in namespace 'coin'"
exit 0
