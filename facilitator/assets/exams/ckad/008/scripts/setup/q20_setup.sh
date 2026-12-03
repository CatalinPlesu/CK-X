#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 20: plain namespace - candidate authors the Widget CRD
# from scratch, applies it and creates two custom resources.

NS=q20

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

rm -rf /opt/course/20
mkdir -p /opt/course/20/out

echo "Setup complete for Question 20: environment ready in namespace 'q20'"
exit 0
