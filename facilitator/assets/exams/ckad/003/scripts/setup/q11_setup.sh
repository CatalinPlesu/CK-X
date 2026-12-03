#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 11: a pod stuck in CrashLoopBackOff

NS=vault

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace vault &> /dev/null; then
    kubectl delete namespace vault --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace vault &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace vault


kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: vault-pod
  namespace: vault
spec:
  containers:
  - name: main
    image: busybox
    command: ["sh", "-c", "sleeeep 3600"]
EOF

mkdir -p /opt/course/11

echo "Setup complete for Question 11: pod 'vault-pod' is crashing in namespace 'vault'"
exit 0
