#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 16: backend deployment (3 replicas, named port) behind a
# normal ClusterIP Service, plus a shell-less pause pod the candidate must debug.

NS=q16

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace q16 &> /dev/null; then
    kubectl delete namespace q16 --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace q16 &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace q16

# Candidate workspace including the output directory for the SRV capture
mkdir -p /opt/course/16/out

# Pre-pull the pause image on the node so the shell-less pod starts fast
docker exec minikube crictl pull registry.k8s.io/pause:3.9 > /dev/null 2>&1 || true

# Backend deployment behind a NORMAL ClusterIP service (the candidate must
# replace it with a headless one), plus the shell-less pod
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: q16
  labels:
    app: backend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      containers:
      - name: backend
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /var/www && echo backend-ok > /var/www/index.html && httpd -f -p 8080 -h /var/www"]
        ports:
        - name: http
          containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: backend
  namespace: q16
spec:
  selector:
    app: backend
  ports:
  - name: http
    port: 8080
    targetPort: 8080
---
apiVersion: v1
kind: Pod
metadata:
  name: shellless
  namespace: q16
spec:
  containers:
  - name: pause
    image: registry.k8s.io/pause:3.9
EOF

kubectl -n q16 wait --for=condition=available deployment/backend --timeout=180s > /dev/null 2>&1 \
    || echo "Warning: backend deployment not available yet"
kubectl -n q16 wait --for=condition=ready pod/shellless --timeout=180s > /dev/null 2>&1 \
    || echo "Warning: shellless pod not ready yet"

echo "Setup complete for Question 16: environment ready in namespace 'q16'"
exit 0
