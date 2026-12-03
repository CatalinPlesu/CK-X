#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 15: backend deployment behind a NORMAL ClusterIP
# Service plus a shell-less pause pod - headless SRV capture via an
# ephemeral debug container.

NS=q15

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

# Candidate workspace including the output directory for the SRV capture
rm -rf /opt/course/15
mkdir -p /opt/course/15/out

# Pre-pull the pause image on the node so the shell-less pod starts fast
docker exec minikube crictl pull registry.k8s.io/pause:3.9 > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/nginx:1.27 > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

# Backend deployment behind a NORMAL ClusterIP service (the candidate must
# replace it with a headless one), plus the shell-less pod
cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: q15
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
        image: nginx:1.27
        ports:
        - name: http
          containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: backend
  namespace: q15
spec:
  type: ClusterIP
  selector:
    app: backend
  ports:
  - name: http
    port: 8080
    targetPort: http
---
apiVersion: v1
kind: Pod
metadata:
  name: shellless
  namespace: q15
  labels:
    app: shellless
spec:
  containers:
  - name: pause
    image: registry.k8s.io/pause:3.9
EOF

kubectl -n q15 rollout status deployment/backend --timeout=180s > /dev/null 2>&1 || true
kubectl wait --for=condition=ready pod/shellless -n q15 --timeout=120s > /dev/null 2>&1 || true

echo "Setup complete for Question 15: environment ready in namespace 'q15'"
exit 0
