#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: plain namespace - candidate creates LimitRange,
# ResourceQuota, an admitted pod and captures a quota rejection.

NS=q11

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/nginx:1.27-alpine > /dev/null 2>&1 || true

rm -rf /opt/course/11
mkdir -p /opt/course/11/out

echo "Setup complete for Question 11: environment ready in namespace 'q11'"
exit 0
