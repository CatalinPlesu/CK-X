#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: plain namespace - candidate builds the CronJob ticker.

NS=q07

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

rm -rf /opt/course/7
mkdir -p /opt/course/7/out

echo "Setup complete for Question 7: environment ready in namespace 'q07'"
exit 0
