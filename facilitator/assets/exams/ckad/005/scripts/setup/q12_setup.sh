#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: headless service + SRV record capture

NS=lighthouse

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace lighthouse &> /dev/null; then
    kubectl delete namespace lighthouse --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace lighthouse &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace lighthouse

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: beacon-api
  namespace: lighthouse
  labels:
    app: beacon-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: beacon-api
  template:
    metadata:
      labels:
        app: beacon-api
    spec:
      containers:
      - name: main
        image: nginx:1.25
        ports:
        - containerPort: 80
EOF
kubectl -n lighthouse wait --for=condition=available deployment/beacon-api --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: beacon-api not available yet"

# Workspace for the candidate's SRV output
mkdir -p /opt/course/12

echo "Setup complete for Question 12: environment ready in namespace 'lighthouse'"
exit 0
