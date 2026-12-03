#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: deployment capsize-agent crash-looping on a missing env var

NS=capsize

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace capsize &> /dev/null; then
    kubectl delete namespace capsize --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace capsize &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace capsize

# Candidate workspace
mkdir -p /opt/course/8

# The container demands MISSING_CONFIG, which setup deliberately does NOT set,
# so it exits 1 immediately and lands in CrashLoopBackOff
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: capsize-agent
  namespace: capsize
  labels:
    app: capsize-agent
spec:
  replicas: 1
  selector:
    matchLabels:
      app: capsize-agent
  template:
    metadata:
      labels:
        app: capsize-agent
    spec:
      containers:
      - name: agent
        image: busybox:1.36
        command:
        - sh
        - -c
        - 'if [ -z "$MISSING_CONFIG" ]; then echo "FATAL: MISSING_CONFIG is not set"; exit 1; fi; echo "capsize-agent starting (config=$MISSING_CONFIG)"; sleep 3600'
EOF

# No wait here: the pod is meant to be crash-looping when the candidate starts
sleep 10

echo "Setup complete for Question 8: environment ready in namespace 'capsize'"
exit 0
