#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: helm template render + kustomize apply (no helm install)

NS=q08

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q08 &> /dev/null; then
    kubectl delete namespace q08 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q08 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q08

# Local Helm chart repository (webchart 0.1.0/0.2.0, shop 1.0.0) and the
# `exam` repo alias so `helm template legacy exam/webchart` works out of the box
source "$(dirname "$0")/00_shared_charts.sh"
ckx_chart_repo_up
helm repo add exam http://localhost:8879 --force-update > /dev/null 2>&1 || true

# Task directory: the candidate redirects `helm template` output here
rm -rf /opt/course/8
mkdir -p /opt/course/8/base

# Best-effort pre-pull so the graded pods start quickly (webchart 0.1.0 renders nginx:1.25)
if command -v minikube > /dev/null 2>&1 && command -v timeout > /dev/null 2>&1; then
    timeout 60 minikube image pull nginx:1.25 > /dev/null 2>&1 || true
fi

echo "Setup complete for Question 8: environment ready in namespace 'q08'"
exit 0
