#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 14: ingress path routing over pre-created backend services

NS=berth

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace berth &> /dev/null; then
    kubectl delete namespace berth --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace berth &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace berth

# Tiny deployments so both backends have running pods
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: berth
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
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: berth
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: web
        image: nginx:1.25
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: api-svc
  namespace: berth
spec:
  selector:
    app: api
  ports:
  - port: 8080
    targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: web-svc
  namespace: berth
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF

echo "Setup complete for Question 14: environment ready in namespace 'berth'"
exit 0
