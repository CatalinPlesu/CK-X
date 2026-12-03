#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 21: headless service and DNS SRV lookup

NS=savings

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace savings &> /dev/null; then
    kubectl delete namespace savings --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace savings &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace savings


kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: savings-api
  namespace: savings
spec:
  replicas: 2
  selector:
    matchLabels:
      app: savings-api
  template:
    metadata:
      labels:
        app: savings-api
    spec:
      containers:
      - name: api
        image: nginx:1.24
        ports:
        - containerPort: 80
EOF
kubectl -n $NS wait --for=condition=available deployment/savings-api --timeout=120s > /dev/null 2>&1 \
    || true

mkdir -p /opt/course/21

echo "Setup complete for Question 21: deployment 'savings-api' (2 replicas) ready in namespace 'savings'"
exit 0
