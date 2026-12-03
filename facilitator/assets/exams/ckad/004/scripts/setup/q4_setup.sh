#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 4: a crashing pod with a one-token typo

NS=quench

# Workspace the candidate uses to stage the corrected manifest
mkdir -p /opt/course/4

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace quench &> /dev/null; then
    kubectl delete namespace quench --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace quench &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace quench

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: quench-agent
  namespace: quench
  labels:
    app: quench-agent
spec:
  containers:
  - name: agent
    image: busybox:1.36
    command: ["sh", "-c", "echo 'quench agent starting' && slep 3600"]
EOF

# The pod crash-loops by design; do not wait for it to become ready.
echo "Setup complete for Question 4: crashing pod 'quench-agent' in 'quench'"
exit 0
