#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: plain namespace - candidate builds secret, SA and
# the projected-token pod plus the automount-disabled pod.

NS=q10

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

rm -rf /opt/course/10
mkdir -p /opt/course/10/out

echo "Setup complete for Question 10: environment ready in namespace 'q10'"
exit 0
