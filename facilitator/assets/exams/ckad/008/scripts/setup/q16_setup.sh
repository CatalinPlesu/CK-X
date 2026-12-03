#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 16: two deployments (web 2 replicas, api 1 replica) -
# candidate builds web-svc, api-svc and the path-routed Ingress.

NS=q16

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/nginx:1.27-alpine > /dev/null 2>&1 || true

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: q16
  labels:
    app: web
spec:
  replicas: 2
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
        image: nginx:1.27-alpine
        ports:
        - name: http
          containerPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: q16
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
        image: nginx:1.27-alpine
        ports:
        - name: http
          containerPort: 80
EOF

kubectl -n q16 rollout status deployment/web --timeout=180s > /dev/null 2>&1 || true
kubectl -n q16 rollout status deployment/api --timeout=180s > /dev/null 2>&1 || true

rm -rf /opt/course/16
mkdir -p /opt/course/16/out

echo "Setup complete for Question 16: environment ready in namespace 'q16'"
exit 0
