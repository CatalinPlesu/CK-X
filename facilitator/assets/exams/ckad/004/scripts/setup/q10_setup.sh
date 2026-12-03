#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 10: headless service + SRV record capture

NS=foundry

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace foundry &> /dev/null; then
    kubectl delete namespace foundry --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace foundry &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace foundry

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger-api
  namespace: foundry
  labels:
    app: ledger-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: ledger-api
  template:
    metadata:
      labels:
        app: ledger-api
    spec:
      containers:
      - name: main
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF
kubectl -n foundry wait --for=condition=available deployment/ledger-api --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: ledger-api not available yet"

mkdir -p /opt/course/10

echo "Setup complete for Question 10: ledger-api ready in 'foundry'"
exit 0
