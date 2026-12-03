#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 19: network policy egress with ipBlock

NS=ledger

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace ledger &> /dev/null; then
    kubectl delete namespace ledger --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace ledger &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace ledger

mkdir -p /opt/course/19

echo "Setup complete for Question 19: environment ready in namespace 'ledger'"
exit 0
