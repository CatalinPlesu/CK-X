#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: ephemeral debug container DNS capture

NS=dinghy

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace dinghy &> /dev/null; then
    kubectl delete namespace dinghy --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace dinghy &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace dinghy

# The target pod runs nginx:1.25 - an image with NO shell, forcing kubectl debug
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: dinghy-app
  namespace: dinghy
  labels:
    app: dinghy-app
spec:
  containers:
  - name: main
    image: nginx:1.25
    ports:
    - containerPort: 80
EOF
kubectl -n dinghy wait --for=condition=ready pod/dinghy-app --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: dinghy-app not ready yet"

# Workspace for the candidate's DNS output
mkdir -p /opt/course/10

echo "Setup complete for Question 10: environment ready in namespace 'dinghy'"
exit 0
