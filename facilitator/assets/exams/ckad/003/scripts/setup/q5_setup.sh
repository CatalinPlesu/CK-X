#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: Helm install with custom values

NS=wealth

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace wealth &> /dev/null; then
    kubectl delete namespace wealth --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace wealth &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace wealth

mkdir -p /opt/course/5


# Pre-add the bitnami repository so the candidate only needs to install
helm repo add bitnami https://charts.bitnami.com/bitnami > /dev/null 2>&1 \
    || echo "Warning: could not add the bitnami helm repository"
helm repo update > /dev/null 2>&1 \
    || echo "Warning: could not update helm repositories"

echo "Setup complete for Question 5: environment ready in namespace 'wealth'"
exit 0
