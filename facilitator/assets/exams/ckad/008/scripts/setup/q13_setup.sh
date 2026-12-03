#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 13: Deployment api with a readiness probe pointed at
# the wrong port (8080) - pods never become Ready until the candidate fixes it.

NS=q13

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
  name: api
  namespace: q13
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
      - name: api
        image: nginx:1.27-alpine
        ports:
        - name: http
          containerPort: 80
        readinessProbe:
          httpGet:
            path: /
            port: 8080
          initialDelaySeconds: 5
EOF

rm -rf /opt/course/13
mkdir -p /opt/course/13/out

echo "Setup complete for Question 13: environment ready in namespace 'q13'"
exit 0
