#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 8: Deployment slow-starter, nginx starts after ~10 seconds

NS=ceres

# Recreate the namespace to guarantee a clean, deterministic state
if kubectl get namespace $NS &> /dev/null; then
    kubectl delete namespace $NS --ignore-not-found=true --wait=true --timeout=60s
    for i in $(seq 1 30); do
        kubectl get namespace $NS &> /dev/null || break
        sleep 2
    done
fi
kubectl create namespace $NS

kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: slow-starter
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels:
      app: slow-starter
  template:
    metadata:
      labels:
        app: slow-starter
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        command: ["/bin/sh", "-c"]
        args:
        - sleep 10 && exec nginx -g 'daemon off;'
        ports:
        - containerPort: 80
EOF

echo "Setup complete for Question 8: Deployment 'slow-starter' ready in namespace 'ceres'"
exit 0
