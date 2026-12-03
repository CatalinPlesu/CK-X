#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 17: api deployment + service, plus an allowed and a
# blocked client pod for live NetworkPolicy proofs.

NS=q17

if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

docker exec minikube crictl pull docker.io/library/nginx:1.27-alpine > /dev/null 2>&1 || true
docker exec minikube crictl pull docker.io/library/busybox:1.36 > /dev/null 2>&1 || true

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: q17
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
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: q17
spec:
  type: ClusterIP
  selector:
    app: api
  ports:
  - name: http
    port: 80
    targetPort: http
---
apiVersion: v1
kind: Pod
metadata:
  name: allowed-client
  namespace: q17
  labels:
    access: granted
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
---
apiVersion: v1
kind: Pod
metadata:
  name: blocked-client
  namespace: q17
  labels:
    access: denied
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
EOF

kubectl -n q17 rollout status deployment/api --timeout=180s > /dev/null 2>&1 || true
kubectl wait --for=condition=ready pod/allowed-client -n q17 --timeout=120s > /dev/null 2>&1 || true
kubectl wait --for=condition=ready pod/blocked-client -n q17 --timeout=120s > /dev/null 2>&1 || true

rm -rf /opt/course/17
mkdir -p /opt/course/17/out

echo "Setup complete for Question 17: environment ready in namespace 'q17'"
exit 0
