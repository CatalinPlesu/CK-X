#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 3: CronJob with concurrency control

NS=treasure

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace treasure &> /dev/null; then
    kubectl delete namespace treasure --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace treasure &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace treasure

mkdir -p /opt/course/3

echo "Setup complete for Question 3: environment ready in namespace 'treasure'"
exit 0
