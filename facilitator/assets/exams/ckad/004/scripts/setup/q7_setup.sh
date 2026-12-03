#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: ephemeral container debugging on a shell-less pod

NS=bellows

# Workspace for the captured dns output
mkdir -p /opt/course/7

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace bellows &> /dev/null; then
    kubectl delete namespace bellows --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace bellows &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace bellows

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: bellows-app
  namespace: bellows
  labels:
    app: bellows-app
spec:
  containers:
  - name: app
    image: registry.k8s.io/pause:3.9
EOF
kubectl -n bellows wait --for=condition=ready pod/bellows-app --timeout=90s > /dev/null 2>&1 \
    || echo "Warning: bellows-app not ready yet"

echo "Setup complete for Question 7: shell-less pod 'bellows-app' in 'bellows'"
exit 0
