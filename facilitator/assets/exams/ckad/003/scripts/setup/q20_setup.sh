#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 20: ingress path-based routing backend services

NS=purse

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace purse &> /dev/null; then
    kubectl delete namespace purse --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace purse &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace purse


# Backing deployments for the two services
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: purse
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
        image: nginx:1.24
        ports:
        - containerPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: purse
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
        image: nginx:1.24
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: api-svc
  namespace: purse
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
  namespace: purse
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
EOF

mkdir -p /opt/course/20

echo "Setup complete for Question 20: services 'api-svc' (8080) and 'web-svc' (80) ready in namespace 'purse'"
exit 0
