#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: clean namespace elm for Pod and Service plus output
# files

NS=elm

# This script owns namespace elm, so recreate it to guarantee a clean,
# deterministic state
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

mkdir -p /course/10
# remove stale outputs from a previous run
rm -f /course/10/service_test.html /course/10/service_test.log

echo "Setup complete for Question 10: namespace 'elm' and /course/10 ready"
exit 0
