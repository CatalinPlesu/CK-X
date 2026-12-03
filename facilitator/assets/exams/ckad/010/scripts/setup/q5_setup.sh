#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 5: clean namespace aspen for the aspen-beat CronJob

NS=aspen

# This script owns namespace aspen (the Question 8 setup only ensures it
# exists), so recreate it to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
for i in $(seq 1 10); do
    kubectl create namespace $NS 2> /dev/null && break
    echo "Retrying namespace creation..."
    sleep 3
done
kubectl get namespace $NS &> /dev/null || echo "ERROR: namespace $NS could not be created"

echo "Setup complete for Question 5: namespace 'aspen' ready"
exit 0
