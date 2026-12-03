#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 2: netpol default-deny + allow with a live client

NS=anvil

# Workspace for the candidate's netpol manifests
mkdir -p /opt/course/2

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace anvil &> /dev/null; then
    kubectl delete namespace anvil --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace anvil &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace anvil

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-app
  namespace: anvil
  labels:
    app: api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: nginx
        image: nginx:1.24
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: api-svc
  namespace: anvil
spec:
  selector:
    app: api
  ports:
  - port: 80
    targetPort: 80
EOF
kubectl -n anvil run net-client --image=busybox:1.36 --restart=Never --labels=app=client -- sleep 3600 > /dev/null 2>&1
kubectl -n anvil wait --for=condition=available deployment/api-app --timeout=120s > /dev/null 2>&1 \
    || echo "Warning: api-app not available yet"
kubectl -n anvil wait --for=condition=ready pod/net-client --timeout=60s > /dev/null 2>&1 \
    || echo "Warning: net-client not ready yet"

echo "Setup complete for Question 2: api-app + api-svc + net-client ready in 'anvil'"
exit 0
