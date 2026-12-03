#!/bin/bash

# Fail loudly: a partially applied setup must never report success.
set -e

# Setup for Question 6: Deployment cassini with 4 replicas and APP_VERSION=1

NS=mercury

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
  name: cassini
  namespace: $NS
spec:
  replicas: 4
  selector:
    matchLabels:
      app: cassini
  template:
    metadata:
      labels:
        app: cassini
    spec:
      containers:
      - name: nginx
        image: nginx:1-alpine
        imagePullPolicy: IfNotPresent
        env:
        - name: APP_VERSION
          value: "1"
        ports:
        - containerPort: 80
EOF

# Wait until the replicas are ready so the later rollout has a stable base
kubectl -n $NS rollout status deployment/cassini --timeout=180s > /dev/null 2>&1

echo "Setup complete for Question 6: Deployment 'cassini' (4 replicas, APP_VERSION=1) ready in namespace 'mercury'"
exit 0
