#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 12: readiness probe pointed at the wrong port

NS=tuyere

# Workspace for the candidate's fix
mkdir -p /opt/course/12

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace tuyere &> /dev/null; then
    kubectl delete namespace tuyere --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace tuyere &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace tuyere

cat <<'EOF' | kubectl apply -f - > /dev/null 2>&1
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tuyere-web
  namespace: tuyere
  labels:
    app: tuyere-web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: tuyere-web
  template:
    metadata:
      labels:
        app: tuyere-web
    spec:
      containers:
      - name: nginx
        image: nginx:1.24
        readinessProbe:
          httpGet:
            path: /
            port: 8080
        ports:
        - containerPort: 80
EOF

echo "Setup complete for Question 12: tuyere-web stuck unready in 'tuyere'"
exit 0
