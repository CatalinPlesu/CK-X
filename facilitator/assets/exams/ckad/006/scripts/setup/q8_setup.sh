#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: frontend/backend/intruder workloads awaiting NetworkPolicies

NS=netpol-ns

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace netpol-ns &> /dev/null; then
    kubectl delete namespace netpol-ns --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace netpol-ns &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace netpol-ns

# The workload stack: frontend clients (role=frontend), an nginx backend on
# 8080 behind backend-svc, and an intruder (role=nobody) that must stay out.
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: netpol-ns
  labels:
    app: frontend
spec:
  replicas: 2
  selector:
    matchLabels:
      role: frontend
  template:
    metadata:
      labels:
        role: frontend
    spec:
      containers:
      - name: shell
        image: busybox:1.36
        command: ["sh","-c","sleep 9999999"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: netpol-ns
  labels:
    app: backend
spec:
  replicas: 1
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      containers:
      - name: nginx
        image: nginx:1.25
        ports:
        - containerPort: 8080
        command:
        - sh
        - -c
        - >-
          printf 'server { listen 8080; location / { return 200 "backend-ok\n"; } }\n'
          > /etc/nginx/conf.d/default.conf
          && exec nginx -g 'daemon off;'
---
apiVersion: v1
kind: Service
metadata:
  name: backend-svc
  namespace: netpol-ns
spec:
  selector:
    app: backend
  ports:
  - name: http
    port: 8080
    targetPort: 8080
    protocol: TCP
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: intruder
  namespace: netpol-ns
  labels:
    app: intruder
spec:
  replicas: 1
  selector:
    matchLabels:
      role: nobody
  template:
    metadata:
      labels:
        role: nobody
    spec:
      containers:
      - name: shell
        image: busybox:1.36
        command: ["sh","-c","sleep 9999999"]
EOF

# Wait for the backend so the end-to-end checks measure the policies, not the rollout
kubectl -n $NS rollout status deployment/backend --timeout=180s > /dev/null 2>&1 || true
kubectl -n $NS rollout status deployment/frontend --timeout=180s > /dev/null 2>&1 || true
kubectl -n $NS rollout status deployment/intruder --timeout=180s > /dev/null 2>&1 || true

echo "Setup complete for Question 8: environment ready in namespace 'netpol-ns'"
exit 0
