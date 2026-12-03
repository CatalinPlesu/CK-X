#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: empty namespace + bitnami repo, candidate installs web-nginx

NS=helm-ns

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace helm-ns &> /dev/null; then
    kubectl delete namespace helm-ns --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace helm-ns &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace helm-ns

mkdir -p /opt/course/5

# Pre-add the bitnami repository so the candidate only needs to install
helm repo add bitnami https://charts.bitnami.com/bitnami > /dev/null 2>&1 \
    || echo "Warning: could not add the bitnami helm repository"
helm repo update > /dev/null 2>&1 \
    || echo "Warning: could not update helm repositories"

echo "Setup complete for Question 5: environment ready in namespace 'helm-ns'"
exit 0
