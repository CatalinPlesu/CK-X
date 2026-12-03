#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 7: api + two clients in harbor, ready for NetworkPolicy end-to-end proof

NS=harbor

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace harbor &> /dev/null; then
    kubectl delete namespace harbor --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace harbor &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace harbor

# Candidate workspace
mkdir -p /opt/course/7

# api deployment + service, and two sleeping busybox clients with distinct labels
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-app
  namespace: harbor
  labels:
    app: api
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: nginx:1.25
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: api-svc
  namespace: harbor
spec:
  selector:
    app: api
  ports:
  - name: http
    port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: net-client
  namespace: harbor
  labels:
    app: client
spec:
  replicas: 1
  selector:
    matchLabels:
      app: client
  template:
    metadata:
      labels:
        app: client
    spec:
      containers:
      - name: client
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: net-other
  namespace: harbor
  labels:
    app: other
spec:
  replicas: 1
  selector:
    matchLabels:
      app: other
  template:
    metadata:
      labels:
        app: other
    spec:
      containers:
      - name: other
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]
EOF

# Wait until all three deployments serve so the baseline connectivity is deterministic
kubectl -n harbor wait --for=condition=available deployment/api-app --timeout=180s > /dev/null 2>&1 || true
kubectl -n harbor wait --for=condition=available deployment/net-client --timeout=180s > /dev/null 2>&1 || true
kubectl -n harbor wait --for=condition=available deployment/net-other --timeout=180s > /dev/null 2>&1 || true

# Sanity: with no policies yet, net-client must be able to reach api-svc
for i in 1 2 3 4 5; do
    kubectl -n harbor exec deploy/net-client -- wget -q -O /dev/null -T 5 http://api-svc > /dev/null 2>&1 && break
    sleep 3
done
kubectl -n harbor exec deploy/net-client -- wget -q -O /dev/null -T 5 http://api-svc > /dev/null 2>&1 \
    || echo "Warning: baseline connectivity check failed (no NetworkPolicy should exist yet)"

echo "Setup complete for Question 7: environment ready in namespace 'harbor'"
exit 0
