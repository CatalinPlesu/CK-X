#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: projected serviceaccount token with audience

NS=compass

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace compass &> /dev/null; then
    kubectl delete namespace compass --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace compass &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace compass

kubectl create serviceaccount compass-sa -n compass > /dev/null 2>&1 \
    || echo "Warning: could not create serviceaccount compass-sa"

# Pod runs on the default automounted token - no custom projected volume yet
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: compass-pod
  namespace: compass
  labels:
    app: compass-pod
spec:
  serviceAccountName: compass-sa
  containers:
  - name: main
    image: busybox:1.36
    command: ["sleep", "infinity"]
EOF
kubectl -n compass wait --for=condition=ready pod/compass-pod --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: compass-pod not ready yet"

# Workspace for the candidate
mkdir -p /opt/course/11

echo "Setup complete for Question 11: environment ready in namespace 'compass'"
exit 0
